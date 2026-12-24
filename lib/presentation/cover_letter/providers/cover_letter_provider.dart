import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/datasources/local_cover_letter_datasource.dart';
import '../../../data/datasources/remote_cover_letter_datasource.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../auth/providers/auth_state_provider.dart';

final localCoverLetterDataSourceProvider =
    Provider<LocalCoverLetterDataSource>((ref) => LocalCoverLetterDataSource());

final remoteCoverLetterDataSourceProvider =
    Provider<RemoteCoverLetterDataSource>(
      (ref) => RemoteCoverLetterDataSource(),
    );

final coverLettersProvider =
    AsyncNotifierProvider<CoverLettersNotifier, List<CoverLetter>>(
      CoverLettersNotifier.new,
    );

class CoverLettersNotifier extends AsyncNotifier<List<CoverLetter>> {
  late final LocalCoverLetterDataSource _local;

  @override
  Future<List<CoverLetter>> build() async {
    _local = ref.read(localCoverLetterDataSourceProvider);
    return _local.getCoverLetters();
  }

  Future<void> save(CoverLetter letter) async {
    await _local.saveCoverLetter(letter);
    state = AsyncData(await _local.getCoverLetters());
    unawaited(ref.read(coverLetterSyncProvider).syncNow(letter));
  }

  Future<void> saveAllLocal(List<CoverLetter> letters) async {
    await _local.saveAll(letters);
    state = AsyncData(await _local.getCoverLetters());
  }

  Future<void> delete(String id) async {
    final current = await _local.getCoverLetters();
    final target = current.where((e) => e.id == id).firstOrNull;
    if (target != null) {
      for (final filePath in [target.pdfPath, target.thumbnailPath]) {
        if (filePath != null && filePath.isNotEmpty) {
          try {
            final file = File(filePath);
            if (await file.exists()) await file.delete();
          } catch (_) {}
        }
      }
    }
    await _local.deleteCoverLetter(id);
    state = AsyncData(await _local.getCoverLetters());
    unawaited(ref.read(coverLetterSyncProvider).deleteNow(id));
  }

  Future<void> refresh() async {
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid != null) {
      await ref.read(coverLetterSyncProvider).initialCloudFetch(uid);
    } else {
      state = AsyncData(await _local.getCoverLetters());
    }
  }

  Future<void> clearAllLocal() async {
    try {
      final current = await _local.getCoverLetters();
      for (final letter in current) {
        for (final filePath in [letter.pdfPath, letter.thumbnailPath]) {
          if (filePath != null && filePath.isNotEmpty) {
            final file = File(filePath);
            if (await file.exists()) await file.delete();
          }
        }
      }
      final dir = await getApplicationDocumentsDirectory();
      final thumbDir = Directory('${dir.path}/cl_thumbs');
      if (await thumbDir.exists()) {
        await thumbDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('[CoverLettersNotifier] Failed clearing local files: $e');
    }
    await _local.clearAll();
    state = const AsyncData([]);
  }
}

final coverLetterSyncProvider = Provider<CoverLetterSyncManager>((ref) {
  final manager = CoverLetterSyncManager(ref);
  ref.onDispose(manager.dispose);
  return manager;
});

class CoverLetterSyncManager {
  CoverLetterSyncManager(this._ref);

  static const String _syncMarkerKey = 'cover_letter_last_synced_uid';

  final Ref _ref;
  bool _isInitialized = false;
  Future<bool>? _inFlightFetch;
  String? _inFlightFetchUid;
  String? _lastFetchedUid;

  RemoteCoverLetterDataSource get _remote =>
      _ref.read(remoteCoverLetterDataSourceProvider);

  String? _currentUid() {
    final fromStream = _ref.read(authStateProvider).valueOrNull?.uid;
    if (fromStream != null) return fromStream;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  bool _isAuthActiveFor(String uid) {
    final auth = _ref.read(authStateProvider);
    if (auth.hasValue) return auth.valueOrNull?.uid == uid;
    try {
      return FirebaseAuth.instance.currentUser?.uid == uid;
    } catch (_) {
      return true;
    }
  }

  void init() {
    if (_isInitialized) return;
    _isInitialized = true;

    final initialUid = _currentUid();
    if (initialUid != null) {
      _lastFetchedUid = initialUid;
      unawaited(initialCloudFetch(initialUid));
    }

    _ref.listen(authStateProvider, (prev, next) {
      if (!next.hasValue) return;
      final user = next.valueOrNull;
      if (user == null) {
        _inFlightFetch = null;
        _inFlightFetchUid = null;
        _lastFetchedUid = null;
        return;
      }
      if (user.uid != _lastFetchedUid) {
        _lastFetchedUid = user.uid;
        unawaited(initialCloudFetch(user.uid));
      }
    });
  }

  Future<bool> initialCloudFetch(String uid) {
    if (_inFlightFetch != null && _inFlightFetchUid == uid) {
      return _inFlightFetch!;
    }
    _inFlightFetchUid = uid;
    late final Future<bool> run;
    run = _runFetch(uid).whenComplete(() {
      if (identical(_inFlightFetch, run)) {
        _inFlightFetch = null;
        _inFlightFetchUid = null;
      }
    });
    _inFlightFetch = run;
    return run;
  }

  Future<bool> _runFetch(String uid) async {
    try {
      final cloud = await _remote.listCoverLetters();
      if (!_isAuthActiveFor(uid)) return false;
      final local = await _ref
          .read(localCoverLetterDataSourceProvider)
          .getCoverLetters();
      if (!_isAuthActiveFor(uid)) return false;

      final merged = <String, CoverLetter>{
        for (final item in local) item.id: item,
      };
      for (final item in cloud) {
        final existing = merged[item.id];
        if (existing == null || item.updatedAt.isAfter(existing.updatedAt)) {
          // Preserve device-local PDF path and thumbnail if they still exist on disk.
          merged[item.id] = item.copyWith(
            pdfPath: existing?.pdfPath ?? item.pdfPath,
            thumbnailPath: existing?.thumbnailPath ?? item.thumbnailPath,
          );
        }
      }

      final sorted = merged.values.toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      await _ref.read(coverLettersProvider.notifier).saveAllLocal(sorted);

      final cloudIds = cloud.map((e) => e.id).toSet();
      for (final item in local) {
        if (!cloudIds.contains(item.id)) {
          unawaited(_remote.saveCoverLetter(item).catchError((_) {}));
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_syncMarkerKey, uid);
      _lastFetchedUid = uid;
      return true;
    } catch (e) {
      if (_lastFetchedUid == uid) _lastFetchedUid = null;
      debugPrint('[CoverLetterSyncManager] Cloud fetch error: $e');
      return false;
    }
  }

  Future<void> syncNow(CoverLetter letter) async {
    final uid = _currentUid();
    if (uid == null) return;
    try {
      await _remote.saveCoverLetter(letter);
    } catch (e) {
      debugPrint('[CoverLetterSyncManager] Save error: $e');
    }
  }

  Future<void> deleteNow(String id) async {
    final uid = _currentUid();
    if (uid == null) return;
    try {
      await _remote.deleteCoverLetter(id);
    } catch (e) {
      debugPrint('[CoverLetterSyncManager] Delete error: $e');
    }
  }

  Future<String> saveLocalPdfBytes(String filename, Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final safeName = filename.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final file = File('${dir.path}/$safeName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<({String pdfPath, String? thumbnailPath})> saveLocalPdfWithThumbnail(
    String letterId,
    String filename,
    Uint8List bytes,
  ) async {
    final pdfPath = await saveLocalPdfBytes(filename, bytes);
    String? thumbnailPath;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final thumbDir = Directory('${dir.path}/cl_thumbs');
      if (!await thumbDir.exists()) {
        await thumbDir.create(recursive: true);
      }
      final safeId = letterId.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final thumbFile = File('${thumbDir.path}/${safeId}_thumb.png');

      final document = await PdfDocument.openData(bytes);
      try {
        final page = await document.getPage(1);
        try {
          final pageImage = await page.render(
            width: page.width * 0.5,
            height: page.height * 0.5,
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );
          if (pageImage != null) {
            await thumbFile.writeAsBytes(pageImage.bytes, flush: true);
            thumbnailPath = thumbFile.path;
          }
        } finally {
          await page.close();
        }
      } finally {
        await document.close();
      }
    } catch (e) {
      debugPrint('[CoverLetterSyncManager] Thumbnail generation failed: $e');
    }
    return (pdfPath: pdfPath, thumbnailPath: thumbnailPath);
  }

  Future<void> clearLocalCache() async {
    _inFlightFetch = null;
    _inFlightFetchUid = null;
    _lastFetchedUid = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_syncMarkerKey);
  }

  void dispose() {}
}
