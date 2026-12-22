import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/completed_cv.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../../domain/entities/cv_data.dart';
import '../../../domain/entities/job_application.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import 'application_library_provider.dart';
import 'completed_cv_provider.dart';
import 'draft_provider.dart';

class WorkspaceFolder {
  WorkspaceFolder(this.key, this.title, this.company);

  final String key;
  final String title;
  final String? company;
  final drafts = <CVData>[];
  final pdfs = <CompletedCV>[];
  final applications = <JobApplication>[];
  final coverLetters = <CoverLetter>[];

  bool get hasActions =>
      drafts.isNotEmpty || applications.isNotEmpty || coverLetters.isNotEmpty;

  DateTime get latest => [
    ...drafts.map((draft) => draft.createdAt),
    ...pdfs.map((pdf) => pdf.generatedAt),
    ...applications.map((app) => DateTime.parse(app.submittedOn)),
    ...coverLetters.map((letter) => letter.updatedAt),
  ].reduce((a, b) => a.isAfter(b) ? a : b);
}

typedef WorkspaceSnapshot = ({
  List<WorkspaceFolder> folders,
  List<CompletedCV> archive,
  List<CoverLetter> standaloneLetters,
});

/// Single shared workspace model grouping drafts, exported CV PDFs, tracked
/// applications, and linked cover letters into application folders.
final workspaceProvider = Provider<WorkspaceSnapshot>((ref) {
  final folders = <String, WorkspaceFolder>{};
  final draftFoldersByTitle = <String, Set<WorkspaceFolder>>{};
  final archive = <CompletedCV>[];
  final standaloneLetters = <CoverLetter>[];

  WorkspaceFolder find(String title, String? company, String id) {
    final key = cvFolderKey(title, company, id);
    return folders.putIfAbsent(key, () => WorkspaceFolder(key, title, company));
  }

  for (final draft in ref.watch(draftsProvider).value ?? const <CVData>[]) {
    final folder = find(draft.jobTitle, draft.company, draft.id);
    folder.drafts.add(draft);
    final title = normalizeCvFolderPart(draft.jobTitle);
    if (title.isNotEmpty) {
      draftFoldersByTitle.putIfAbsent(title, () => {}).add(folder);
    }
  }

  for (final pdf
      in ref.watch(completedCVProvider).value ?? const <CompletedCV>[]) {
    final source = pdf.sourceDraftId;
    if (source != null && source.isNotEmpty) {
      find(pdf.jobTitle, pdf.company, source).pdfs.add(pdf);
      continue;
    }
    final title = normalizeCvFolderPart(pdf.jobTitle);
    final employer = normalizeCvFolderPart(pdf.company ?? '');
    final matches = (draftFoldersByTitle[title] ?? const <WorkspaceFolder>{})
        .where(
          (folder) =>
              employer.isEmpty ||
              normalizeCvFolderPart(folder.company ?? '') == employer,
        );
    final folder = matches.singleOrNull;
    if (folder == null) {
      archive.add(pdf);
      continue;
    }
    folder.pdfs.add(
      pdf.copyWith(
        jobTitle: folder.title,
        company: folder.company,
        sourceDraftId: folder.drafts.first.id,
      ),
    );
  }

  for (final app
      in ref.watch(applicationLibraryProvider).value?.applications ??
          const <JobApplication>[]) {
    find(app.jobTitle, app.company, app.sourceDraftId).applications.add(app);
  }

  for (final letter
      in ref.watch(coverLettersProvider).value ?? const <CoverLetter>[]) {
    final source = letter.sourceDraftId;
    if (source != null && source.isNotEmpty) {
      find(letter.jobTitle, letter.company, source).coverLetters.add(letter);
      continue;
    }
    final title = normalizeCvFolderPart(letter.jobTitle);
    final employer = normalizeCvFolderPart(letter.company ?? '');
    final matches = (draftFoldersByTitle[title] ?? const <WorkspaceFolder>{})
        .where(
          (folder) =>
              employer.isEmpty ||
              normalizeCvFolderPart(folder.company ?? '') == employer,
        );
    final folder = matches.singleOrNull;
    if (folder != null) {
      folder.coverLetters.add(letter);
    } else {
      standaloneLetters.add(letter);
    }
  }

  for (final folder in folders.values) {
    folder.drafts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    folder.pdfs.sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
    folder.applications.sort((a, b) => b.submittedOn.compareTo(a.submittedOn));
    folder.coverLetters.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  return (
    folders: folders.values.toList()
      ..sort((a, b) => b.latest.compareTo(a.latest)),
    archive: archive..sort((a, b) => b.generatedAt.compareTo(a.generatedAt)),
    standaloneLetters: standaloneLetters
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
  );
});
