import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/app_user.dart';
import '../datasources/remote_user_datasource.dart';
import '../utils/data_error_mapper.dart';
import '../../core/services/payment_service.dart';
import '../../core/services/analytics_service.dart';

class FirebaseAuthRepository implements AuthRepository {
  static final Expando<Future<void>> _googleSignInInit =
      Expando<Future<void>>();

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final RemoteUserDataSource remoteDataSource;

  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    required this.remoteDataSource,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Future<void> _ensureGoogleSignInInitialized() {
    final existing = _googleSignInInit[_googleSignIn];
    if (existing != null) return existing;

    final future = _googleSignIn.initialize().catchError((Object e) {
      _googleSignInInit[_googleSignIn] = null;
      throw e;
    });
    _googleSignInInit[_googleSignIn] = future;
    return future;
  }

  Future<void> _signOutGoogleSafely() async {
    final initFuture = _googleSignInInit[_googleSignIn];
    if (initFuture == null) return;
    try {
      await initFuture;
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  AppUser? _mapFirebaseUser(fb.User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  Future<void> _recordAuthentication(
    String uid, {
    required String method,
    required bool isNewAccount,
  }) async {
    final analytics = AnalyticsService();
    await analytics.identifyUser(uid);
    analytics.trackGrowth('auth_succeeded', {
      'method': method,
      'account_status': isNewAccount ? 'new' : 'returning',
    });
  }

  void _recordAuthFailure(String method, Object error) {
    final reason = switch (error) {
      fb.FirebaseAuthException(:final code) => code,
      GoogleSignInException(:final code) => code.name,
      _ => 'unexpected',
    };
    AnalyticsService().trackGrowth('auth_failed', {
      'method': method,
      'reason': reason,
    });
  }

  @override
  Stream<AppUser?> get authStateChanges =>
      _firebaseAuth.userChanges().map(_mapFirebaseUser);

  @override
  AppUser? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

  @override
  Future<AppUser?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    AnalyticsService().trackGrowth('auth_attempted', {'method': 'email_login'});
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _mapFirebaseUser(userCredential.user);
      if (user != null) {
        await _recordAuthentication(
          user.uid,
          method: 'email_login',
          isNewAccount: false,
        );
        await PaymentService.login(user.uid);
      }
      return user;
    } catch (e) {
      _recordAuthFailure('email_login', e);
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<AppUser?> signUpWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    AnalyticsService().trackGrowth('auth_attempted', {
      'method': 'email_signup',
    });
    var accountCreated = false;
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        accountCreated = true;
        await _recordAuthentication(
          user.uid,
          method: 'email_signup',
          isNewAccount: true,
        );
        await user.updateDisplayName(name);
        await user.sendEmailVerification();
        await user.reload();
        await PaymentService.login(user.uid);
      }

      return _mapFirebaseUser(_firebaseAuth.currentUser);
    } catch (e) {
      if (accountCreated) {
        AnalyticsService().trackGrowth('signup_setup_failed');
      } else {
        _recordAuthFailure('email_signup', e);
      }
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _signOutGoogleSafely(),
        PaymentService.logout(),
        AnalyticsService().reset().catchError((_) {}),
      ]);
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    AnalyticsService().trackGrowth('auth_attempted', {'method': 'google'});
    try {
      await _ensureGoogleSignInInitialized();
      final googleUser =
          await _googleSignIn.attemptLightweightAuthentication() ??
          await _googleSignIn.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final authorization = await googleUser.authorizationClient
          .authorizeScopes(['email']);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authorization.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);
      final user = _mapFirebaseUser(userCredential.user);
      if (user != null) {
        await _recordAuthentication(
          user.uid,
          method: 'google',
          isNewAccount: userCredential.additionalUserInfo?.isNewUser == true,
        );
        await PaymentService.login(user.uid);
      }
      return user;
    } catch (e) {
      _recordAuthFailure('google', e);
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<void> deleteAccount({bool confirmSubscriptionLoss = false}) async {
    try {
      await remoteDataSource.deleteAccount(
        confirmSubscriptionLoss: confirmSubscriptionLoss,
      );
      await signOut();
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _firebaseAuth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<void> reloadUser() async {
    try {
      await _firebaseAuth.currentUser?.reload();
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }
}
