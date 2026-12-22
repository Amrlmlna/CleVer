import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/cover_letter.dart';

class LocalCoverLetterDataSource {
  static const String storageKey = 'local_cover_letters_v1';

  Future<List<CoverLetter>> getCoverLetters() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded
          .map((e) => CoverLetter.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAll(List<CoverLetter> letters) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = List<CoverLetter>.from(letters)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await prefs.setString(
      storageKey,
      jsonEncode(sorted.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveCoverLetter(CoverLetter letter) async {
    final current = await getCoverLetters();
    final idx = current.indexWhere((e) => e.id == letter.id);
    if (idx >= 0) {
      current[idx] = letter;
    } else {
      current.insert(0, letter);
    }
    await saveAll(current);
  }

  Future<void> deleteCoverLetter(String id) async {
    final current = await getCoverLetters();
    current.removeWhere((e) => e.id == id);
    await saveAll(current);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}
