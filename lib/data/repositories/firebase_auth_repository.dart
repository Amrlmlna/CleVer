import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/auth_analytics.dart';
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

  static final _verification = VerificationTracker(
    AnalyticsService().trackGrowth,
    (key) async =>
        (await SharedPreferences.getInstance()).getBool(key) ?? false,
    (key, pending) async {
      final prefs = await SharedPreferences.getInstance();
      if (pending) {
        await prefs.setBool(key, true);
      } else {
        await prefs.remove(key);
      }
    },
  );

  void _observeVerification(fb.User? user) {
    try {
      if (user == null ||
          !user.providerData.any((p) => p.providerId == 'password')) {
        return;
      }
      final uid = user.uid;
      unawaited(
        _verification.observe(
          uid,
          user.emailVerified,
          () => _firebaseAuth.currentUser?.uid == uid,
        ),
      );
    } catch (_) {
      // Optional provider metadata must never interrupt the auth stream.
    }
  }

  AuthAttempt _start(String method) =>
      AuthAttempt(AnalyticsService().trackGrowth, const Uuid().v4(), method);

  Future<void> _recordAuthentication(
    String uid, {
    required AuthAttempt attempt,
    required bool isNewAccount,
  }) async {
    await AnalyticsService().identifyUser(uid);
    attempt.succeed(isNewAccount: isNewAccount);
  }

  String _reason(Object error) => switch (error) {
    fb.FirebaseAuthException(:final code) => code,
    GoogleSignInException(:final code) => code.name,
    _ => 'unexpected',
  };

  @override
  Stream<AppUser?> get authStateChanges =>
      _firebaseAuth.userChanges().map((user) {
        _observeVerification(user);
        return _mapFirebaseUser(user);
      });

  @override
  AppUser? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

  @override
  Future<AppUser?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final attempt = _start('email_login');
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _mapFirebaseUser(userCredential.user);
      if (user == null) {
        attempt.fail('missing_user');
      } else {
        await _recordAuthentication(
          user.uid,
          attempt: attempt,
          isNewAccount: false,
        );
        _observeVerification(userCredential.user);
        await PaymentService.login(user.uid);
      }
      return user;
    } catch (e) {
      attempt.fail(_reason(e));
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<AppUser?> signUpWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    final attempt = _start('email_signup');
    var accountCreated = false;
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        attempt.fail('missing_user');
      } else {
        accountCreated = true;
        await _recordAuthentication(
          user.uid,
          attempt: attempt,
          isNewAccount: true,
        );
        _observeVerification(user);
        attempt.stage = 'display_name';
        await user.updateDisplayName(name);
        attempt.stage = 'send_verification';
        await user.sendEmailVerification();
        attempt.stage = 'reload';
        await user.reload();
        attempt.stage = 'billing_login';
        await PaymentService.login(user.uid);
      }

      return _mapFirebaseUser(_firebaseAuth.currentUser);
    } catch (e) {
      if (accountCreated) {
        attempt.setupFailed(_reason(e));
      } else {
        attempt.fail(_reason(e));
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
    final attempt = _start('google');
    try {
      await _ensureGoogleSignInInitialized();
      attempt.enter('lightweight');
      var googleUser = await _googleSignIn.attemptLightweightAuthentication();
      if (googleUser == null) {
        attempt.enter('interactive');
        googleUser = await _googleSignIn.authenticate();
      }
      attempt.enter('authorize');

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final authorization = await googleUser.authorizationClient
          .authorizeScopes(['email']);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authorization.accessToken,
        idToken: googleAuth.idToken,
      );

      attempt.enter('firebase');
      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);
      final user = _mapFirebaseUser(userCredential.user);
      if (user == null) {
        attempt.fail('missing_user');
      } else {
        await _recordAuthentication(
          user.uid,
          attempt: attempt,
          isNewAccount: userCredential.additionalUserInfo?.isNewUser == true,
        );
        await PaymentService.login(user.uid);
      }
      return user;
    } catch (e) {
      attempt.fail(_reason(e));
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    try {
      final user = _firebaseAuth.currentUser;
      final email = user?.email;
      if (user == null || email == null || email.isEmpty) {
        throw FirebaseAuthException(code: 'user-not-found');
      }
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      await user.getIdToken(true);
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }

  @override
  Future<void> reauthenticateWithGoogle() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw FirebaseAuthException(code: 'user-not-found');
      }
      await _ensureGoogleSignInInitialized();
      final googleUser = await _googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final authorization = await googleUser.authorizationClient
          .authorizeScopes(['email']);

      final credential = GoogleAuthProvider.credential(
        accessToken: authorization.accessToken,
        idToken: googleAuth.idToken,
      );
      await user.reauthenticateWithCredential(credential);
      await user.getIdToken(true);
    } catch (e) {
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
      _observeVerification(_firebaseAuth.currentUser);
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }
}
