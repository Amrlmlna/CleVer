import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:clever/core/config/api_config.dart';
import 'package:clever/core/router/app_router.dart';
import 'package:clever/core/router/app_routes.dart';
import 'package:clever/core/services/notification_service.dart';
import 'package:clever/core/utils/image_normalizer.dart';
import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/data/datasources/remote_library_datasource.dart';
import 'package:clever/data/datasources/remote_user_datasource.dart';
import 'package:clever/data/repositories/api_completed_cv_repository.dart';
import 'package:clever/data/repositories/firebase_auth_repository.dart';
import 'package:clever/domain/entities/certification.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/education.dart';
import 'package:clever/domain/entities/experience.dart';
import 'package:clever/main.dart' show buildGlobalErrorWidget;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeFirebaseAuth implements fb.FirebaseAuth {
  int signOutCalls = 0;

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGoogleSignIn implements GoogleSignIn {
  int initCalls = 0;
  int signOutCalls = 0;
  bool throwOnSignOut = false;

  @override
  Future<void> initialize({
    String? clientId,
    String? serverClientId,
    String? nonce,
    String? hostedDomain,
  }) async {
    initCalls++;
  }

  @override
  Future<GoogleSignInAccount?>? attemptLightweightAuthentication({
    bool reportAllExceptions = false,
  }) => Future.value(null);

  @override
  Future<GoogleSignInAccount> authenticate({
    List<String> scopeHint = const <String>[],
  }) {
    throw StateError('user canceled');
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (throwOnSignOut) {
      throw StateError('google sign out failed');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubRemoteLibraryDataSource extends RemoteLibraryDataSource {
  final List<Map<String, dynamic>> docs;

  _StubRemoteLibraryDataSource(this.docs);

  @override
  Future<List<Map<String, dynamic>>> listCompleted() async => docs;
}

class _ThrowingMap extends Fake implements Map<String, dynamic> {
  @override
  Object? operator [](Object? key) {
    if (key == 'id') return 'bad-cv';
    throw const FormatException('corrupt field');
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await dotenv.load(fileName: '.env');

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('purchases_flutter'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('posthog_flutter'),
      (_) async => null,
    );
  });

  group('1. NotificationService channel localization race & debug ErrorWidget', () {
    tearDown(NotificationService.resetForTesting);

    test(
      'updateChannelLocalization before init() stores localized strings for init()',
      () async {
        NotificationService.resetForTesting();

        await NotificationService.updateChannelLocalization(
          cvChannelName: 'Pembuatan CV',
          cvChannelDesc: 'Notifikasi pembuatan CV',
          generalChannelName: 'Notifikasi Umum',
          generalChannelDesc: 'Pemberitahuan aplikasi',
        );

        final resolved = NotificationService.resolveChannelConfig();
        expect(resolved.cvChannelName, 'Pembuatan CV');
        expect(resolved.cvChannelDesc, 'Notifikasi pembuatan CV');
        expect(resolved.generalChannelName, 'Notifikasi Umum');
        expect(resolved.generalChannelDesc, 'Pemberitahuan aplikasi');
      },
    );

    testWidgets(
      'buildGlobalErrorWidget shows exception text in debug when l10n is null and shrinks in release',
      (tester) async {
        final details = FlutterErrorDetails(
          exception: StateError('early bootstrap boom'),
        );

        await tester.pumpWidget(
          buildGlobalErrorWidget(details, isDebug: true),
        );
        expect(find.textContaining('early bootstrap boom'), findsOneWidget);

        await tester.pumpWidget(
          buildGlobalErrorWidget(details, isDebug: false),
        );
        expect(find.byType(SizedBox), findsOneWidget);
        expect(find.textContaining('early bootstrap boom'), findsNothing);
      },
    );
  });

  group('2. ImageNormalizer PNG extension parity', () {
    test('cropToSquare writes a .png file matching PNG bytes', () async {
      final tempDir = await Directory.systemTemp.createTemp('img_norm_test_');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'getTemporaryDirectory') return tempDir.path;
            return null;
          });
      addTearDown(() async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      // Valid 1x1 transparent PNG
      final pngBytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
      );
      final inputFile = File('${tempDir.path}/input.png');
      await inputFile.writeAsBytes(pngBytes);

      final output = await ImageNormalizer.cropToSquare(inputFile);
      expect(output.path.endsWith('.png'), isTrue);
      final outBytes = await output.readAsBytes();
      // PNG magic header: 89 50 4E 47
      expect(outBytes.take(4).toList(), [0x89, 0x50, 0x4E, 0x47]);
    });
  });

  group('3. FirebaseAuthRepository google_sign_in v7 lifecycle', () {
    test('signOut before GoogleSignIn init does not invoke GoogleSignIn.signOut', () async {
      final fbAuth = _FakeFirebaseAuth();
      final google = _FakeGoogleSignIn();
      final repo = FirebaseAuthRepository(
        firebaseAuth: fbAuth,
        googleSignIn: google,
        remoteDataSource: RemoteUserDataSource(),
      );

      await repo.signOut();

      expect(fbAuth.signOutCalls, 1);
      expect(google.initCalls, 0);
      expect(google.signOutCalls, 0);
    });

    test('signInWithGoogle memoizes initialize() and signOut guards failures', () async {
      final fbAuth = _FakeFirebaseAuth();
      final google = _FakeGoogleSignIn()..throwOnSignOut = true;
      final repo = FirebaseAuthRepository(
        firebaseAuth: fbAuth,
        googleSignIn: google,
        remoteDataSource: RemoteUserDataSource(),
      );

      await expectLater(repo.signInWithGoogle(), throwsA(anything));
      await expectLater(repo.signInWithGoogle(), throwsA(anything));
      expect(google.initCalls, 1);

      await repo.signOut();
      expect(fbAuth.signOutCalls, 1);
      expect(google.signOutCalls, 1);
    });
  });

  group('4. ApiConfig.getAuthHeaders resilience', () {
    test('preserves X-Device-Id even when token retrieval throws', () async {
      final headers = await ApiConfig.getAuthHeaders(
        tokenProvider: () async => throw StateError('firebase unavailable'),
        deviceIdProvider: () async => 'device-abc',
      );

      expect(headers['X-Device-Id'], 'device-abc');
      expect(headers.containsKey('Authorization'), isFalse);
      expect(headers['Content-Type'], 'application/json');
    });

    test('includes both Authorization and X-Device-Id when available', () async {
      final headers = await ApiConfig.getAuthHeaders(
        tokenProvider: () async => 'jwt-token',
        deviceIdProvider: () async => 'device-abc',
      );

      expect(headers['Authorization'], 'Bearer jwt-token');
      expect(headers['X-Device-Id'], 'device-abc');
    });
  });

  group('5. ApiException.errorMessage & SSE event: error status codes', () {
    test('errorMessage prefers message, falls back to error', () {
      expect(
        ApiException(
          409,
          responseBody: jsonEncode({
            'code': 'ACTIVE_SUBSCRIPTION_GUARD',
            'error': 'Active subscription',
            'message': 'Cancel your subscription first.',
          }),
        ).errorMessage,
        'Cancel your subscription first.',
      );
      expect(
        ApiException(
          400,
          responseBody: jsonEncode({'message': 'Only message'}),
        ).errorMessage,
        'Only message',
      );
      expect(
        ApiException(
          400,
          responseBody: jsonEncode({'error': 'Only error'}),
        ).errorMessage,
        'Only error',
      );
    });

    test('SSE error event maps status/code to proper HTTP statusCode', () async {
      Future<int> runSseError(Map<String, dynamic> payload) async {
        final client = MockClient.streaming((request, bodyStream) async {
          final sse = 'event: error\ndata: ${jsonEncode(payload)}\n\n';
          return http.StreamedResponse(
            Stream.value(utf8.encode(sse)),
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        });
        final ds = RemoteCVDataSource(httpClient: client);
        try {
          await ds.tailorProfile(
            masterProfileJson: const {},
            jobInputJson: const {'jobTitle': 'Dev'},
            onStage: (_) {},
          );
          fail('Expected ApiException');
        } on ApiException catch (e) {
          return e.statusCode;
        }
      }

      expect(await runSseError({'code': 'RATE_LIMIT', 'error': 'slow down'}), 429);
      expect(await runSseError({'code': 'PAYMENT_REQUIRED', 'error': 'upgrade'}), 402);
      expect(await runSseError({'code': 'EMAIL_NOT_VERIFIED', 'error': 'verify'}), 403);
      expect(await runSseError({'status': 401, 'error': 'expired'}), 401);
      expect(await runSseError({'error': 'internal'}), 500);
    });
  });

  group('6. LLM numeric JSON coercion & CompletedCV resilience', () {
    test('Certification, Education, and Experience coerce numeric values safely', () {
      final cert = Certification.fromJson({
        'id': 101,
        'name': 'AWS',
        'issuer': 'Amazon',
        'date': 2024,
      });
      expect(cert.id, '101');
      expect(cert.name, 'AWS');

      final edu = Education.fromJson({
        'id': 202,
        'degree': 'CS',
        'schoolName': 'UI',
        'startDate': 2019,
        'endDate': 2023,
        'gpa': 3.85,
      });
      expect(edu.id, '202');
      expect(edu.startDate, '2019');
      expect(edu.endDate, '2023');
      expect(edu.gpa, '3.85');

      final exp = Experience.fromJson({
        'id': 303,
        'jobTitle': 'Engineer',
        'companyName': 'Acme',
        'startDate': 2021,
        'endDate': 2024,
        'description': 'Built systems',
      });
      expect(exp.id, '303');
      expect(exp.startDate, '2021');
      expect(exp.endDate, '2024');
    });

    test('CompletedCV.fromJson parses Firestore timestamp maps', () {
      const epochSec = 1700000000;
      final expected = DateTime.fromMillisecondsSinceEpoch(epochSec * 1000);

      final fromUnderscore = CompletedCV.fromJson({
        'id': 'cv1',
        'jobTitle': 'Dev',
        'templateId': 'ats',
        'pdfPath': '/tmp/a.pdf',
        'generatedAt': {'_seconds': epochSec, '_nanoseconds': 0},
      });
      final fromPlain = CompletedCV.fromJson({
        'id': 'cv2',
        'jobTitle': 'Dev',
        'templateId': 'ats',
        'pdfPath': '/tmp/b.pdf',
        'generatedAt': {'seconds': epochSec},
      });

      expect(fromUnderscore.generatedAt, expected);
      expect(fromPlain.generatedAt, expected);
    });

    test('ApiCompletedCVRepository isolates malformed entries per item', () async {
      final repo = ApiCompletedCVRepository(
        dataSource: _StubRemoteLibraryDataSource([
          _ThrowingMap(),
          {
            'id': 'good-1',
            'jobTitle': 'Backend Engineer',
            'templateId': 'ats',
            'pdfPath': '/tmp/good.pdf',
            'generatedAt': '2026-01-01T00:00:00.000Z',
          },
        ]),
      );

      final result = await repo.getCompletedCVs('uid-1');
      expect(result, hasLength(1));
      expect(result.single.id, 'good-1');
    });
  });

  group('7. Router ?return=1 guard', () {
    test(
      'blocks already-authenticated post-onboarding user on /login?return=1 and /signup?return=1',
      () {
        final guard = ReturnAuthGuard();

        expect(
          guard.redirect(
            uri: Uri.parse('${AppRoutes.login}?return=1'),
            onboardingCompleted: true,
            isAuthenticated: true,
          ),
          AppRoutes.home,
        );
        expect(
          guard.redirect(
            uri: Uri.parse('${AppRoutes.signup}?return=1'),
            onboardingCompleted: true,
            isAuthenticated: true,
          ),
          AppRoutes.home,
        );
      },
    );

    test(
      'keeps unauthenticated ?return=1 user through sign-in until route leaves auth, then blocks re-entry',
      () {
        final guard = ReturnAuthGuard();
        final loginReturn = Uri.parse('${AppRoutes.login}?return=1');
        final signupReturn = Uri.parse('${AppRoutes.signup}?return=1');

        // Enter /login?return=1 while unauthenticated
        expect(
          guard.redirect(
            uri: loginReturn,
            onboardingCompleted: true,
            isAuthenticated: false,
          ),
          isNull,
        );
        // Switch to /signup?return=1 while still unauthenticated
        expect(
          guard.redirect(
            uri: signupReturn,
            onboardingCompleted: true,
            isAuthenticated: false,
          ),
          isNull,
        );
        // Sign-in completes -> stays on auth route so caller can pop(true)
        expect(
          guard.redirect(
            uri: signupReturn,
            onboardingCompleted: true,
            isAuthenticated: true,
          ),
          isNull,
        );
        // Page pops back to home -> clears allowReturnAuthPop
        guard.onRoutePathChanged(AppRoutes.home);

        // Re-entering /login?return=1 while already authenticated bounces home
        expect(
          guard.redirect(
            uri: loginReturn,
            onboardingCompleted: true,
            isAuthenticated: true,
          ),
          AppRoutes.home,
        );
      },
    );
  });
}
