import 'package:flutter/foundation.dart';
import '../datasources/remote_library_datasource.dart';
import '../../domain/entities/completed_cv.dart';
import '../utils/data_error_mapper.dart';

/// Stage 0: the completed-CV library is served by the backend API instead of
/// direct Firestore writes (docs/2026-10-31-encryption-architecture.md §3) so
/// server-side encryption can cover it. Same method signatures as the old
/// Firestore repository — the sync providers swap without changes. The record
/// is written by this app through `PUT /cv/completed/:cvId` (the backend also
/// supports an opt-in server-written record via `serverRecord: true` on
/// `/cv/generate`, which this build does not send — that path is reserved for
/// a future client that consumes the returned `completedCv`).
class ApiCompletedCVRepository {
  final RemoteLibraryDataSource dataSource;

  ApiCompletedCVRepository({RemoteLibraryDataSource? dataSource})
    : dataSource = dataSource ?? RemoteLibraryDataSource();

  Future<void> saveCompletedCV(String uid, CompletedCV cv) async {
    try {
      await dataSource.saveCompleted(cv.id, cv.toJson());
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }

  Future<List<CompletedCV>> getCompletedCVs(String uid) async {
    try {
      final docs = await dataSource.listCompleted();
      final cvs = <CompletedCV>[];
      for (final doc in docs) {
        try {
          cvs.add(CompletedCV.fromJson(doc));
        } catch (e) {
          debugPrint(
            '[ApiCompletedCVRepository] Skipping malformed completed CV ${doc['id']}: $e',
          );
        }
      }
      return cvs;
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }

  Future<void> deleteCompletedCV(String uid, String cvId) async {
    try {
      await dataSource.deleteCompleted(cvId);
    } catch (e) {
      throw DataErrorMapper.map(e);
    }
  }
}
