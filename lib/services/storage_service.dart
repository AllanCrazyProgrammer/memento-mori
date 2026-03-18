import 'package:shared_preferences/shared_preferences.dart';
import '../models/journal_entry.dart';

/// Abstract contract — swap to FirebaseStorageService later without touching UI.
abstract class StorageService {
  Future<List<JournalEntry>> loadEntries();
  Future<void> saveEntry(JournalEntry entry);
  Future<void> updateEntry(JournalEntry entry);
  Future<void> deleteEntry(String id);
}

class LocalStorageService implements StorageService {
  static const _key = 'journal_entries';

  @override
  Future<List<JournalEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw.map(JournalEntry.decode).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> saveEntry(JournalEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.add(entry.encode());
    await prefs.setStringList(_key, raw);
  }

  @override
  Future<void> updateEntry(JournalEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final entries = raw.map(JournalEntry.decode).toList();
    final idx = entries.indexWhere((e) => e.id == entry.id);
    if (idx != -1) {
      entries[idx] = entry;
      await prefs.setStringList(
        _key,
        entries.map((e) => e.encode()).toList(),
      );
    }
  }

  @override
  Future<void> deleteEntry(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final entries = raw.map(JournalEntry.decode).toList();
    entries.removeWhere((e) => e.id == id);
    await prefs.setStringList(
      _key,
      entries.map((e) => e.encode()).toList(),
    );
  }
}
