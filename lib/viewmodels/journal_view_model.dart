import 'package:flutter/material.dart';
import '../data/journal_repository.dart';
import '../data/journal_storage.dart';
import '../models/journal_entry.dart';

class JournalViewModel extends ChangeNotifier {
  final JournalRepository repo;

  JournalViewModel({required this.repo});

  final TextEditingController searchController = TextEditingController();

  bool newestFirst = true;
  bool isLoading = true;

  Future<void> init() async {
    searchController.addListener(notifyListeners);
    await load();
  }

  @override
  void dispose() {
    searchController.removeListener(notifyListeners);
    searchController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    isLoading = true;
    notifyListeners();

    final items = await JournalStorage.load();
    repo.replaceAll(items);

    isLoading = false;
    notifyListeners();
  }

  Future<void> persist() async {
    await JournalStorage.save(repo.getAll());
  }

  List<JournalEntry> visibleItems() {
    final q = searchController.text.trim().toLowerCase();

    final list = repo
        .getAll()
        .where((e) {
          if (q.isEmpty) return true;
          return e.title.toLowerCase().contains(q) ||
              e.content.toLowerCase().contains(q);
        })
        .toList();

    list.sort((a, b) {
      final aDate = a.updatedAt;
      final bDate = b.updatedAt;
      return newestFirst ? bDate.compareTo(aDate) : aDate.compareTo(bDate);
    });

    return list;
  }

  Future<void> addEntry(JournalEntry entry) async {
    repo.add(entry);
    await persist();
    notifyListeners();
  }

  Future<void> updateEntry(JournalEntry entry) async {
    repo.update(entry);
    await persist();
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    repo.delete(id);
    await persist();
    notifyListeners();
  }

  void toggleSort() {
    newestFirst = !newestFirst;
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    notifyListeners();
  }
}

