import 'package:clever/data/utils/data_error_mapper.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('a legacy PDF recovers its path and surfaces a refresh failure', () async {
    dotenv.testLoad(fileInput: 'BASE_URL=https://api.test/api');
    final container = ProviderContainer(
      overrides: [authStateProvider.overrideWith((_) => Stream.value(null))],
    );
    addTearDown(container.dispose);
    await container.read(completedCVProvider.future);

    final cv = CompletedCV(
      id: 'legacy-cv',
      jobTitle: 'Engineer',
      templateId: 'ATS',
      pdfPath: '',
      remotePdfUrl:
          'https://storage.googleapis.com/bucket/pdfs/user/My%20CV.pdf?expired=1',
      generatedAt: DateTime(2026, 5, 1),
    );
    final requests = <Uri>[];
    final download = http.runWithClient(
      () => container.read(completedCVProvider.notifier).downloadCVFile(cv),
      () => MockClient((request) async {
        requests.add(request.url);
        return http.Response(
          '{"error":"This PDF is no longer available in cloud storage.","code":"PDF_NOT_FOUND"}',
          404,
        );
      }),
    );

    await expectLater(
      download,
      throwsA(isA<DataError>().having((e) => e.code, 'code', 'PDF_NOT_FOUND')),
    );
    expect(requests, [
      Uri.https('api.test', '/api/cv/url', {'path': 'pdfs/user/My CV.pdf'}),
    ]);
    expect(container.read(downloadingCVsProvider), isEmpty);
  });
}
