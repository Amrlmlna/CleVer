import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../../domain/entities/cover_letter.dart';
import 'remote_cv_datasource.dart';

class CoverLetterPdfExportResult {
  const CoverLetterPdfExportResult({
    required this.pdfBytes,
    required this.pdfUrl,
    required this.remotePath,
    required this.filename,
    required this.templateId,
    required this.fromCache,
    this.remainingFreeExports,
  });

  final Uint8List pdfBytes;
  final String pdfUrl;
  final String remotePath;
  final String filename;
  final String templateId;
  final bool fromCache;
  final int? remainingFreeExports;
}

class RemoteCoverLetterDataSource {
  RemoteCoverLetterDataSource({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  static String get _baseUrl => ApiConfig.baseUrl;

  Future<Map<String, dynamic>> generateCoverLetter({
    required Map<String, dynamic> masterProfileJson,
    required Map<String, dynamic> jobInputJson,
    String? recipientName,
    String? recipientTitle,
    required CoverLetterTone tone,
    required CoverLetterLength length,
    required String locale,
    String? userNote,
    String? tailoredCvSummary,
    String? sourceDraftId,
    void Function(String stage)? onStage,
  }) async {
    final uri = Uri.parse('$_baseUrl/cover-letter/generate');
    final headers = await ApiConfig.getAuthHeaders();
    final payload = jsonEncode({
      'masterProfile': masterProfileJson,
      'jobInput': jobInputJson,
      if (recipientName != null && recipientName.trim().isNotEmpty)
        'recipientName': recipientName.trim(),
      if (recipientTitle != null && recipientTitle.trim().isNotEmpty)
        'recipientTitle': recipientTitle.trim(),
      'tone': tone.apiValue,
      'length': length.apiValue,
      'locale': locale == 'en' ? 'en' : 'id',
      if (userNote != null && userNote.trim().isNotEmpty)
        'userNote': userNote.trim(),
      if (tailoredCvSummary != null && tailoredCvSummary.trim().isNotEmpty)
        'tailoredCvSummary': tailoredCvSummary.trim(),
      if (sourceDraftId != null && sourceDraftId.isNotEmpty)
        'sourceDraftId': sourceDraftId,
    });

    if (onStage == null) {
      final response = await _httpClient
          .post(uri, headers: headers, body: payload)
          .timeout(const Duration(seconds: 45));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      throw ApiException(response.statusCode, responseBody: response.body);
    }

    final request = http.Request('POST', uri)
      ..headers.addAll({
        ...headers,
        'Accept': 'text/event-stream',
        'X-No-Compression': '1',
      })
      ..body = payload;

    final streamed = await _httpClient
        .send(request)
        .timeout(const Duration(seconds: 45));

    if (streamed.statusCode != 200) {
      final body = await streamed.stream.bytesToString();
      throw ApiException(streamed.statusCode, responseBody: body);
    }

    final contentType = streamed.headers['content-type'] ?? '';
    if (!contentType.contains('text/event-stream')) {
      final body = await streamed.stream.bytesToString();
      return jsonDecode(body) as Map<String, dynamic>;
    }

    var currentEvent = '';
    final dataLines = <String>[];
    Map<String, dynamic>? finalPayload;

    void flushEvent() {
      if (dataLines.isEmpty) {
        currentEvent = '';
        return;
      }
      final rawData = dataLines.join('\n');
      dataLines.clear();
      final eventName = currentEvent;
      currentEvent = '';

      if (eventName == 'stage') {
        final decoded = jsonDecode(rawData);
        if (decoded is Map<String, dynamic>) {
          final stage = decoded['stage'] as String?;
          if (stage != null && stage.isNotEmpty) onStage(stage);
        }
      } else if (eventName == 'done') {
        finalPayload = jsonDecode(rawData) as Map<String, dynamic>;
      } else if (eventName == 'error') {
        throw ApiException(500, responseBody: rawData);
      }
    }

    await for (final line
        in streamed.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .timeout(const Duration(seconds: 45))) {
      if (line.isEmpty) {
        flushEvent();
      } else if (line.startsWith('event:')) {
        currentEvent = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        dataLines.add(line.substring(5).trimLeft());
      }
    }
    flushEvent();

    if (finalPayload == null) {
      throw ApiException(
        500,
        responseBody: '{"error":"Stream ended before completion"}',
      );
    }
    return finalPayload!;
  }

  Future<Map<String, dynamic>> rewriteCoverLetter({
    required CoverLetterRewriteSection section,
    String? currentText,
    Map<String, dynamic>? currentLetterJson,
    required CoverLetterRewriteMode mode,
    String? customInstruction,
    required String locale,
    String? jobTitle,
    String? company,
  }) async {
    final response = await _httpClient
        .post(
          Uri.parse('$_baseUrl/cover-letter/rewrite'),
          headers: await ApiConfig.getAuthHeaders(),
          body: jsonEncode({
            'section': section.apiValue,
            if (currentText != null) 'currentText': currentText,
            if (currentLetterJson != null) 'currentLetter': currentLetterJson,
            'mode': mode.apiValue,
            if (customInstruction != null && customInstruction.trim().isNotEmpty)
              'customInstruction': customInstruction.trim(),
            'locale': locale == 'en' ? 'en' : 'id',
            if (jobTitle != null) 'jobTitle': jobTitle,
            if (company != null) 'company': company,
          }),
        )
        .timeout(const Duration(seconds: 40));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(response.statusCode, responseBody: response.body);
  }

  Future<CoverLetterPdfExportResult> exportPdf({
    required Map<String, dynamic> letterDataJson,
    required String templateId,
    required String locale,
    String? coverLetterId,
  }) async {
    final response = await _httpClient
        .post(
          Uri.parse('$_baseUrl/cover-letter/pdf'),
          headers: await ApiConfig.getAuthHeaders(),
          body: jsonEncode({
            if (coverLetterId != null) 'coverLetterId': coverLetterId,
            'templateId': templateId,
            'locale': locale == 'en' ? 'en' : 'id',
            'letterData': letterDataJson,
          }),
        )
        .timeout(const Duration(seconds: 120));

    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, responseBody: response.body);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final pdfUrl = (data['pdfUrl'] ?? '').toString();
    final remotePath = (data['remotePath'] ?? '').toString();
    final filename = (data['filename'] ?? 'CoverLetter.pdf').toString();
    final resolvedTemplate = (data['templateId'] ?? templateId).toString();
    final fromCache = data['fromCache'] == true;
    final remaining = data['remainingFreeExports'] is num
        ? (data['remainingFreeExports'] as num).toInt()
        : null;

    if (pdfUrl.isEmpty) {
      throw http.ClientException('Generated cover letter PDF URL is empty');
    }

    final pdfResponse = await _httpClient
        .get(Uri.parse(pdfUrl))
        .timeout(const Duration(seconds: 60));
    if (pdfResponse.statusCode != 200) {
      throw ApiException(
        pdfResponse.statusCode,
        responseBody: 'Failed to download generated cover letter PDF',
      );
    }

    return CoverLetterPdfExportResult(
      pdfBytes: pdfResponse.bodyBytes,
      pdfUrl: pdfUrl,
      remotePath: remotePath,
      filename: filename,
      templateId: resolvedTemplate,
      fromCache: fromCache,
      remainingFreeExports: remaining,
    );
  }

  Future<String> getFreshUrl(String remotePath) async {
    final uri = Uri.parse(
      '$_baseUrl/cover-letter/url',
    ).replace(queryParameters: {'path': remotePath});
    final response = await _httpClient
        .get(uri, headers: await ApiConfig.getAuthHeaders())
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, responseBody: response.body);
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['pdfUrl'] ?? '').toString();
  }

  Future<List<CoverLetter>> listCoverLetters() async {
    final response = await _httpClient
        .get(
          Uri.parse('$_baseUrl/cover-letters'),
          headers: await ApiConfig.getAuthHeaders(),
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, responseBody: response.body);
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['coverLetters'] as List? ?? const [];
    return list
        .map((e) => CoverLetter.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveCoverLetter(CoverLetter letter) async {
    final response = await _httpClient
        .put(
          Uri.parse('$_baseUrl/cover-letters/${letter.id}'),
          headers: await ApiConfig.getAuthHeaders(),
          body: jsonEncode(letter.toJson(includeLocalPath: false)),
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, responseBody: response.body);
    }
  }

  Future<void> deleteCoverLetter(String id) async {
    final response = await _httpClient
        .delete(
          Uri.parse('$_baseUrl/cover-letters/$id'),
          headers: await ApiConfig.getAuthHeaders(),
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, responseBody: response.body);
    }
  }
}
