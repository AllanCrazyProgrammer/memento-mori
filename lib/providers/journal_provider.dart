import 'package:flutter/foundation.dart';

import '../models/journal_entry.dart';
import '../services/storage_service.dart';

class JournalProvider extends ChangeNotifier {
  final StorageService _storage;
  List<JournalEntry> _entries = [];
  bool _loading = false;

  JournalProvider(this._storage);

  List<JournalEntry> get entries => List.unmodifiable(_entries);
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _entries = await _storage.loadEntries();
    _loading = false;
    notifyListeners();
  }

  Future<void> add(JournalEntry entry) async {
    await _storage.saveEntry(entry);
    _entries.insert(0, entry);
    notifyListeners();
  }

  Future<void> update(JournalEntry entry) async {
    await _storage.updateEntry(entry);
    final idx = _entries.indexWhere((e) => e.id == entry.id);
    if (idx != -1) {
      _entries[idx] = entry;
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    await _storage.deleteEntry(id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  List<JournalEntry> entriesForDate(DateTime date) => _entries
      .where((e) =>
          e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day)
      .toList();

  int get streak {
    if (_entries.isEmpty) return 0;

    final daysWithEntries = <DateTime>{};
    for (final e in _entries) {
      daysWithEntries.add(DateTime(e.date.year, e.date.month, e.date.day));
    }

    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    int count = 0;

    if (!daysWithEntries.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }

    while (daysWithEntries.contains(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }

    return count;
  }
}
