import 'dart:convert';

class CompletedCV {
  final String id;
  final String jobTitle;
  final String? company;
  final String? sourceDraftId;
  final String templateId;
  final String pdfPath;
  final String? remotePdfUrl;
  final String? remotePath;
  final String? thumbnailPath;
  final DateTime generatedAt;

  const CompletedCV({
    required this.id,
    required this.jobTitle,
    this.company,
    this.sourceDraftId,
    required this.templateId,
    required this.pdfPath,
    this.remotePdfUrl,
    this.remotePath,
    this.thumbnailPath,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'jobTitle': jobTitle,
    'company': company,
    'sourceDraftId': sourceDraftId,
    'templateId': templateId,
    'pdfPath': pdfPath,
    'remotePdfUrl': remotePdfUrl,
    'remotePath': remotePath,
    'thumbnailPath': thumbnailPath,
    'generatedAt': generatedAt.toIso8601String(),
  };

  static DateTime _parseDateTime(dynamic raw) {
    if (raw is String) {
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    if (raw is Map) {
      final secs = raw['_seconds'] ?? raw['seconds'];
      if (secs is num) {
        return DateTime.fromMillisecondsSinceEpoch((secs * 1000).round());
      }
    }
    return DateTime.now();
  }

  factory CompletedCV.fromJson(Map<String, dynamic> json) => CompletedCV(
    id: json['id']?.toString() ?? '',
    jobTitle: json['jobTitle']?.toString() ?? '',
    company: json['company'] as String?,
    sourceDraftId: json['sourceDraftId'] as String?,
    templateId: json['templateId']?.toString() ?? '',
    pdfPath: json['pdfPath']?.toString() ?? '',
    remotePdfUrl: json['remotePdfUrl']?.toString(),
    remotePath: json['remotePath']?.toString(),
    thumbnailPath: json['thumbnailPath']?.toString(),
    generatedAt: _parseDateTime(json['generatedAt']),
  );

  CompletedCV copyWith({
    String? id,
    String? jobTitle,
    String? company,
    String? sourceDraftId,
    String? templateId,
    String? pdfPath,
    String? remotePdfUrl,
    String? remotePath,
    String? thumbnailPath,
    DateTime? generatedAt,
  }) {
    return CompletedCV(
      id: id ?? this.id,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      sourceDraftId: sourceDraftId ?? this.sourceDraftId,
      templateId: templateId ?? this.templateId,
      pdfPath: pdfPath ?? this.pdfPath,
      remotePdfUrl: remotePdfUrl ?? this.remotePdfUrl,
      remotePath: remotePath ?? this.remotePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  static List<CompletedCV> listFromJsonString(String jsonString) {
    final list = jsonDecode(jsonString) as List;
    return list
        .map((e) => CompletedCV.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String listToJsonString(List<CompletedCV> cvs) {
    return jsonEncode(cvs.map((e) => e.toJson()).toList());
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompletedCV &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          jobTitle == other.jobTitle &&
          company == other.company &&
          sourceDraftId == other.sourceDraftId &&
          templateId == other.templateId &&
          pdfPath == other.pdfPath &&
          remotePdfUrl == other.remotePdfUrl &&
          remotePath == other.remotePath &&
          thumbnailPath == other.thumbnailPath &&
          generatedAt == other.generatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      jobTitle.hashCode ^
      company.hashCode ^
      sourceDraftId.hashCode ^
      templateId.hashCode ^
      pdfPath.hashCode ^
      remotePdfUrl.hashCode ^
      remotePath.hashCode ^
      thumbnailPath.hashCode ^
      generatedAt.hashCode;
}
