import '../models/journal_entry.dart';

class JournalRepository {
  final List<JournalEntry> _items = [];

  List<JournalEntry> getAll() => List.unmodifiable(_items);

  void replaceAll(List<JournalEntry> items) {
    _items
      ..clear()
      ..addAll(items);
  }

  void add(JournalEntry entry) {
    _items.add(entry);
  }

  void update(JournalEntry entry) {
    final index = _items.indexWhere((e) => e.id == entry.id);
    if (index == -1) return;
    _items[index] = entry;
  }

  void delete(String id) {
    _items.removeWhere((e) => e.id == id);
  }
}