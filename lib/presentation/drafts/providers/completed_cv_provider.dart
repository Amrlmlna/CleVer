import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../../../domain/entities/completed_cv.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../providers/completed_cv_sync_provider.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/config/api_config.dart';
import 'package:pdfx/pdfx.dart';

const _storageKey = 'completed_cvs';

class CompletedCVNotifier extends AsyncNotifier<List<CompletedCV>> {
  @override
  Future<List<CompletedCV>> build() async {
    final cvs = await _loadFromStorage();

    unawaited(Future.microtask(() => _migrationCheck(cvs)));

    return cvs;
  }

  Future<List<CompletedCV>> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      return CompletedCV.listFromJsonString(jsonString);
    } catch (e) {
      debugPrint("Error parsing local CVs: $e");
      return [];
    }
  }

  Future<void> _saveToStorage(List<CompletedCV> cvs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, CompletedCV.listToJsonString(cvs));
  }

  Future<void> _migrationCheck(List<CompletedCV> current) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    final migrationKey = 'migration_checked_${user.uid}';
    if (prefs.getBool(migrationKey) == true) return;

    try {
      bool hasChanges = false;
      final updatedList = List<CompletedCV>.from(current);

      final storageService = StorageService();
      final syncManager = ref.read(completedCVSyncProvider);

      for (int i = 0; i < updatedList.length; i++) {
        final cv = updatedList[i];

        if (cv.remotePath == null && cv.remotePdfUrl != null) {
          final recoveredPath = _recoverPathFromUrl(cv.remotePdfUrl!);
          if (recoveredPath != null) {
            debugPrint(
              "[Migration] Recovered path for CV ${cv.id}: $recoveredPath",
            );
            updatedList[i] = updatedList[i].copyWith(remotePath: recoveredPath);
            hasChanges = true;
            await syncManager.syncCVNow(updatedList[i]);
          }
        }

        if (updatedList[i].remotePdfUrl == null ||
            updatedList[i].remotePath == null) {
          final file = File(updatedList[i].pdfPath);
          if (await file.exists()) {
            debugPrint(
              "[Migration] Uploading local CV ${updatedList[i].id} to cloud...",
            );
            final uploadResult = await storageService.uploadCompletedCV(file);
            if (uploadResult != null) {
              updatedList[i] = updatedList[i].copyWith(
                remotePdfUrl: uploadResult['pdfUrl'],
                remotePath: uploadResult['remotePath'],
              );
              await syncManager.syncCVNow(updatedList[i]);
              hasChanges = true;
            }
          }
        } else {
          await syncManager.syncCVNow(updatedList[i]);
        }
      }

      if (hasChanges) {
        await _saveToStorage(updatedList);
        state = AsyncData(updatedList);
      }

      await prefs.setBool(migrationKey, true);
    } catch (e) {
      debugPrint("[Migration] Migration failed with error: $e");
    }
  }

  String? _recoverPathFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      if (uri.host == 'storage.googleapis.com') {
        final segments = uri.pathSegments;
        if (segments.length >= 2) {
          return segments.skip(1).join('/');
        }
      } else if (uri.host.contains('.storage.googleapis.com')) {
        return uri.pathSegments.join('/');
      }
    } catch (e) {
      debugPrint("Path recovery failed: $e");
    }
    return null;
  }

  Future<void> mergeRemoteCVs(List<CompletedCV> remoteCVs) async {
    final localCVs = await future;
    final updatedList = List<CompletedCV>.from(localCVs);
    bool hasChanges = false;

    for (final remote in remoteCVs) {
      final existsIndex = updatedList.indexWhere((l) => l.id == remote.id);
      if (existsIndex == -1) {
        updatedList.add(remote);
        hasChanges = true;
      } else {
        final local = updatedList[existsIndex];
        if ((local.remotePdfUrl == null && remote.remotePdfUrl != null) ||
            (local.remotePath == null && remote.remotePath != null)) {
          updatedList[existsIndex] = local.copyWith(
            remotePdfUrl: remote.remotePdfUrl,
            remotePath: remote.remotePath,
          );
          hasChanges = true;
        }
      }
    }

    if (hasChanges) {
      updatedList.sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
      await _saveToStorage(updatedList);
      state = AsyncData(updatedList);
    }
  }

  Future<void> addCompletedCV(CompletedCV cv) async {
    final current = state.value ?? [];
    final updated = [cv, ...current];
    await _saveToStorage(updated);
    state = AsyncData(updated);

    try {
      await ref.read(completedCVSyncProvider).syncCVNow(cv);
    } catch (e) {
      debugPrint('[CompletedCVNotifier] Cloud sync failed (saved locally): $e');
    }
  }

  Future<void> deleteCompletedCV(String id) async {
    final current = state.value ?? [];
    final index = current.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final cv = current[index];

    // 1. Delete from GCS bucket (fire-and-forget — don't block UI)
    if (cv.remotePath != null && cv.remotePath!.isNotEmpty) {
      final storageService = StorageService();
      unawaited(
        storageService
            .deleteCompletedCVFromStorage(cv.remotePath!)
            .then((ok) {
              if (!ok) {
                debugPrint(
                  '[Delete] GCS cleanup failed for ${cv.remotePath} — orphan may remain',
                );
              }
            })
            .catchError((Object e) {
              debugPrint('[Delete] GCS cleanup error for ${cv.remotePath}: $e');
            }),
      );
    }

    // 2. Delete local PDF file
    if (cv.pdfPath.isNotEmpty) {
      final pdfFile = File(cv.pdfPath);
      if (await pdfFile.exists()) await pdfFile.delete();
    }

    // 3. Delete local thumbnail
    if (cv.thumbnailPath != null && cv.thumbnailPath!.isNotEmpty) {
      final thumbFile = File(cv.thumbnailPath!);
      if (await thumbFile.exists()) await thumbFile.delete();
    }

    // 4. Delete Firestore record
    await ref.read(completedCVSyncProvider).deleteCV(id);

    // 5. Update local state
    final latest = state.value ?? current;
    final updated = latest.where((c) => c.id != id).toList();
    await _saveToStorage(updated);
    state = AsyncData(updated);
  }

  Future<void> clearAllLocal() async {
    try {
      final storageDir = await getStorageDir();
      if (await storageDir.exists()) {
        await storageDir.delete(recursive: true);
      }
      final thumbDir = await getThumbnailDir();
      if (await thumbDir.exists()) {
        await thumbDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('[CompletedCVNotifier] Failed clearing local files: $e');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    state = const AsyncData([]);
  }

  Future<CompletedCV> downloadCVFile(CompletedCV cv) async {
    final downloadingSet = ref.read(downloadingCVsProvider.notifier);
    downloadingSet.update((state) => {...state, cv.id});

    debugPrint("[Download] Starting download for CV: ${cv.id}");
    debugPrint("[Download] Remote Path: ${cv.remotePath}");
    debugPrint("[Download] Original URL: ${cv.remotePdfUrl}");

    try {
      String? downloadUrl = cv.remotePdfUrl;
      String? effectiveRemotePath = cv.remotePath;

      if (effectiveRemotePath == null || effectiveRemotePath.isEmpty) {
        if (cv.remotePdfUrl != null) {
          effectiveRemotePath = _recoverPathFromUrl(cv.remotePdfUrl!);
          if (effectiveRemotePath != null) {
            debugPrint(
              "[Download] Proactively recovered path: $effectiveRemotePath",
            );

            final updatedCV = cv.copyWith(remotePath: effectiveRemotePath);
            final current = state.value ?? [];
            final updatedList = current
                .map((item) => item.id == cv.id ? updatedCV : item)
                .toList();
            await _saveToStorage(updatedList);
            state = AsyncData(updatedList);

            await ref.read(completedCVSyncProvider).syncCVNow(updatedCV);
          }
        }
      }

      if (effectiveRemotePath != null && effectiveRemotePath.isNotEmpty) {
        try {
          final authHeaders = await ApiConfig.getAuthHeaders();
          final refreshUri = Uri.parse(
            '${ApiConfig.baseUrl}/cv/url',
          ).replace(queryParameters: {'path': effectiveRemotePath});

          debugPrint("[Download] Refreshing URL via: $refreshUri");

          final refreshResponse = await http
              .get(refreshUri, headers: authHeaders)
              .timeout(const Duration(seconds: 30));

          if (refreshResponse.statusCode == 200) {
            final data = jsonDecode(refreshResponse.body);
            downloadUrl = data['pdfUrl'];
            debugPrint("[Download] URL refreshed successfully.");
          } else {
            debugPrint(
              "[Download] URL refresh FAILED: ${refreshResponse.statusCode} - ${refreshResponse.body}",
            );
          }
        } catch (e) {
          debugPrint("[Download] Exception during URL refresh: $e");
        }
      }

      if (downloadUrl == null || downloadUrl.isEmpty) {
        throw Exception("No download URL available. Please sync first.");
      }

      debugPrint("[Download] Fetching file from: $downloadUrl");
      final response = await http
          .get(Uri.parse(downloadUrl))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final storageDir = await getStorageDir();
        final rawName = cv.pdfPath.split(RegExp(r'[/\\]')).last.trim();
        final fileName = rawName.isNotEmpty && rawName.endsWith('.pdf')
            ? rawName
            : '${cv.id.isNotEmpty ? cv.id : DateTime.now().millisecondsSinceEpoch}.pdf';
        final localFile = File("${storageDir.path}/$fileName");

        await localFile.writeAsBytes(bytes);
        debugPrint("[Download] File saved to: ${localFile.path}");

        // 3. Regenerate thumbnail locally
        String? thumbnailPath;
        try {
          final thumbDir = await getThumbnailDir();
          final thumbFile = File('${thumbDir.path}/${cv.id}_thumb.png');

          final document = await PdfDocument.openData(bytes);
          final page = await document.getPage(1);
          final pageImage = await page.render(
            width: page.width * 0.5,
            height: page.height * 0.5,
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );

          if (pageImage != null) {
            await thumbFile.writeAsBytes(pageImage.bytes);
            thumbnailPath = thumbFile.path;
          }
          await page.close();
          await document.close();
        } catch (e) {
          debugPrint("[Download] Thumbnail regeneration failed: $e");
        }

        final updatedCV = cv.copyWith(
          pdfPath: localFile.path,
          thumbnailPath: thumbnailPath,
          remotePath: effectiveRemotePath ?? cv.remotePath,
          remotePdfUrl: downloadUrl,
        );

        final current = state.value ?? [];
        final updatedList = current
            .map((item) => item.id == cv.id ? updatedCV : item)
            .toList();

        await _saveToStorage(updatedList);
        state = AsyncData(updatedList);
        debugPrint("[Download] State updated successfully.");
        return updatedCV;
      } else {
        debugPrint(
          "[Download] GCS Download FAILED: ${response.statusCode} - ${response.body}",
        );
        throw Exception(
          "GCS Error ${response.statusCode}: Link expired or invalid.",
        );
      }
    } catch (e) {
      debugPrint("[Download] Critical failure: $e");
      rethrow;
    } finally {
      downloadingSet.update(
        (state) => state.where((id) => id != cv.id).toSet(),
      );
    }
  }

  static Future<Directory> getStorageDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final cvDir = Directory('${appDir.path}/completed_cvs');
    if (!await cvDir.exists()) {
      await cvDir.create(recursive: true);
    }
    return cvDir;
  }

  static Future<Directory> getThumbnailDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final thumbDir = Directory('${appDir.path}/cv_thumbnails');
    if (!await thumbDir.exists()) {
      await thumbDir.create(recursive: true);
    }
    return thumbDir;
  }
}

final completedCVProvider =
    AsyncNotifierProvider<CompletedCVNotifier, List<CompletedCV>>(
      () => CompletedCVNotifier(),
    );

final downloadingCVsProvider = StateProvider<Set<String>>((ref) => {});
