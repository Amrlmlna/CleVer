import 'package:equatable/equatable.dart';
import 'job_application.dart';

enum CoverLetterTone {
  professional('professional'),
  confident('confident'),
  warm('warm'),
  concise('concise');

  const CoverLetterTone(this.apiValue);
  final String apiValue;

  static CoverLetterTone fromApi(String? raw) => values.firstWhere(
    (e) => e.apiValue == raw,
    orElse: () => CoverLetterTone.professional,
  );
}

enum CoverLetterLength {
  short('short'),
  standard('standard');

  const CoverLetterLength(this.apiValue);
  final String apiValue;

  static CoverLetterLength fromApi(String? raw) => values.firstWhere(
    (e) => e.apiValue == raw,
    orElse: () => CoverLetterLength.standard,
  );
}

enum CoverLetterRewriteSection {
  opening('opening'),
  body('body'),
  closing('closing'),
  full('full');

  const CoverLetterRewriteSection(this.apiValue);
  final String apiValue;
}

enum CoverLetterRewriteMode {
  moreConcise('more_concise'),
  moreFormal('more_formal'),
  moreConfident('more_confident'),
  warmer('warmer'),
  custom('custom');

  const CoverLetterRewriteMode(this.apiValue);
  final String apiValue;
}

class CoverLetter extends Equatable {
  const CoverLetter({
    required this.id,
    this.sourceDraftId,
    required this.jobTitle,
    this.company,
    this.recipientName,
    this.recipientTitle,
    this.tone = CoverLetterTone.professional,
    this.length = CoverLetterLength.standard,
    this.locale = 'id',
    this.templateId = 'ats',
    required this.subject,
    required this.salutation,
    required this.opening,
    required this.bodyParagraphs,
    required this.closing,
    required this.signOff,
    this.highlightsUsed = const [],
    this.pdfPath,
    this.pdfUrl,
    this.remotePath,
    this.thumbnailPath,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? sourceDraftId;
  final String jobTitle;
  final String? company;
  final String? recipientName;
  final String? recipientTitle;
  final CoverLetterTone tone;
  final CoverLetterLength length;
  final String locale;
  final String templateId;
  final String subject;
  final String salutation;
  final String opening;
  final List<String> bodyParagraphs;
  final String closing;
  final String signOff;
  final List<String> highlightsUsed;
  final String? pdfPath;
  final String? pdfUrl;
  final String? remotePath;
  final String? thumbnailPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get folderKey => cvFolderKey(jobTitle, company, sourceDraftId ?? id);

  bool get hasExportedPdf =>
      (remotePath != null && remotePath!.isNotEmpty) ||
      (pdfPath != null && pdfPath!.isNotEmpty);

  int get wordCount {
    final combined = [
      salutation,
      opening,
      ...bodyParagraphs,
      closing,
      signOff,
    ].join(' ').trim();
    if (combined.isEmpty) return 0;
    return combined.split(RegExp(r'\s+')).length;
  }

  String toPlainText({String? senderName, bool includeSubject = true}) {
    final buffer = StringBuffer();
    if (includeSubject && subject.trim().isNotEmpty) {
      buffer.writeln(subject.trim());
      buffer.writeln();
    }
    buffer.writeln(salutation.trim());
    buffer.writeln();
    if (opening.trim().isNotEmpty) {
      buffer.writeln(opening.trim());
      buffer.writeln();
    }
    for (final paragraph in bodyParagraphs) {
      if (paragraph.trim().isNotEmpty) {
        buffer.writeln(paragraph.trim());
        buffer.writeln();
      }
    }
    if (closing.trim().isNotEmpty) {
      buffer.writeln(closing.trim());
      buffer.writeln();
    }
    buffer.writeln(signOff.trim());
    if (senderName != null && senderName.trim().isNotEmpty) {
      buffer.writeln(senderName.trim());
    }
    return buffer.toString().trim();
  }

  CoverLetter copyWith({
    String? id,
    String? sourceDraftId,
    bool clearSourceDraftId = false,
    String? jobTitle,
    String? company,
    String? recipientName,
    String? recipientTitle,
    CoverLetterTone? tone,
    CoverLetterLength? length,
    String? locale,
    String? templateId,
    String? subject,
    String? salutation,
    String? opening,
    List<String>? bodyParagraphs,
    String? closing,
    String? signOff,
    List<String>? highlightsUsed,
    String? pdfPath,
    String? pdfUrl,
    String? remotePath,
    String? thumbnailPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CoverLetter(
      id: id ?? this.id,
      sourceDraftId: clearSourceDraftId
          ? null
          : (sourceDraftId ?? this.sourceDraftId),
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      recipientName: recipientName ?? this.recipientName,
      recipientTitle: recipientTitle ?? this.recipientTitle,
      tone: tone ?? this.tone,
      length: length ?? this.length,
      locale: locale ?? this.locale,
      templateId: templateId ?? this.templateId,
      subject: subject ?? this.subject,
      salutation: salutation ?? this.salutation,
      opening: opening ?? this.opening,
      bodyParagraphs: bodyParagraphs ?? this.bodyParagraphs,
      closing: closing ?? this.closing,
      signOff: signOff ?? this.signOff,
      highlightsUsed: highlightsUsed ?? this.highlightsUsed,
      pdfPath: pdfPath ?? this.pdfPath,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      remotePath: remotePath ?? this.remotePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson({bool includeLocalPath = true}) => {
    'id': id,
    if (sourceDraftId != null) 'sourceDraftId': sourceDraftId,
    'jobTitle': jobTitle,
    if (company != null) 'company': company,
    if (recipientName != null) 'recipientName': recipientName,
    if (recipientTitle != null) 'recipientTitle': recipientTitle,
    'tone': tone.apiValue,
    'length': length.apiValue,
    'locale': locale,
    'templateId': templateId,
    'subject': subject,
    'salutation': salutation,
    'opening': opening,
    'bodyParagraphs': bodyParagraphs,
    'closing': closing,
    'signOff': signOff,
    'highlightsUsed': highlightsUsed,
    if (includeLocalPath && pdfPath != null) 'pdfPath': pdfPath,
    if (includeLocalPath && thumbnailPath != null)
      'thumbnailPath': thumbnailPath,
    if (pdfUrl != null) 'pdfUrl': pdfUrl,
    if (remotePath != null) 'remotePath': remotePath,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CoverLetter.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    final created = parseDate(json['createdAt']);
    final updated = json['updatedAt'] != null
        ? parseDate(json['updatedAt'])
        : created;
    final rawParagraphs = json['bodyParagraphs'];
    final paragraphs = rawParagraphs is List
        ? rawParagraphs.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    final rawHighlights = json['highlightsUsed'];
    final highlights = rawHighlights is List
        ? rawHighlights.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    return CoverLetter(
      id: (json['id'] ?? '').toString(),
      sourceDraftId: json['sourceDraftId']?.toString(),
      jobTitle: (json['jobTitle'] ?? '').toString(),
      company: json['company']?.toString(),
      recipientName: json['recipientName']?.toString(),
      recipientTitle: json['recipientTitle']?.toString(),
      tone: CoverLetterTone.fromApi(json['tone']?.toString()),
      length: CoverLetterLength.fromApi(json['length']?.toString()),
      locale: (json['locale'] ?? 'id').toString(),
      templateId: (json['templateId'] ?? 'ats').toString(),
      subject: (json['subject'] ?? '').toString(),
      salutation: (json['salutation'] ?? '').toString(),
      opening: (json['opening'] ?? '').toString(),
      bodyParagraphs: paragraphs,
      closing: (json['closing'] ?? '').toString(),
      signOff: (json['signOff'] ?? '').toString(),
      highlightsUsed: highlights,
      pdfPath: json['pdfPath']?.toString(),
      pdfUrl: json['pdfUrl']?.toString(),
      remotePath: json['remotePath']?.toString(),
      thumbnailPath: json['thumbnailPath']?.toString(),
      createdAt: created,
      updatedAt: updated,
    );
  }

  @override
  List<Object?> get props => [
    id,
    sourceDraftId,
    jobTitle,
    company,
    recipientName,
    recipientTitle,
    tone,
    length,
    locale,
    templateId,
    subject,
    salutation,
    opening,
    bodyParagraphs,
    closing,
    signOff,
    highlightsUsed,
    pdfPath,
    pdfUrl,
    remotePath,
    thumbnailPath,
    createdAt,
    updatedAt,
  ];
}
