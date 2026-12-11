import 'dart:convert';

enum JobApplicationStatus { pending, accepted, rejected }

String normalizeCvFolderPart(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

String cvFolderKey(String title, String? company, String sourceDraftId) {
  final employer = normalizeCvFolderPart(company ?? '');
  return jsonEncode([
    normalizeCvFolderPart(title),
    employer,
    employer.isEmpty ? sourceDraftId : '',
  ]);
}

class JobApplication {
  JobApplication.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      jobTitle = json['jobTitle'] as String,
      company = json['company'] as String?,
      sourceDraftId = json['sourceDraftId'] as String,
      submittedOn = json['submittedOn'] as String,
      posting = json['posting'] as String?,
      status = JobApplicationStatus.values.byName(json['status'] as String),
      revision = json['revision'] as int,
      pdfIds = Set<String>.from(json['pdfIds'] as List),
      reminderAt = switch (json['reminder']) {
        {'at': final int at} => DateTime.fromMillisecondsSinceEpoch(
          at,
          isUtc: true,
        ),
        _ => null,
      };

  final String id;
  final String jobTitle;
  final String? company;
  final String sourceDraftId;
  final String submittedOn;
  final String? posting;
  final JobApplicationStatus status;
  final int revision;
  final Set<String> pdfIds;
  final DateTime? reminderAt;

  String get folderKey => cvFolderKey(jobTitle, company, sourceDraftId);
}

class ApplicationNotification {
  ApplicationNotification.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      applicationId = json['applicationId'] as String,
      createdAt = DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      isRead = json['isRead'] == true;

  final String id;
  final String applicationId;
  final DateTime createdAt;
  final bool isRead;
}
