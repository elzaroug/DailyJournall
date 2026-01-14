import 'package:flutter_test/flutter_test.dart';
import 'package:final_project/data/journal_repository.dart';
import 'package:final_project/models/journal_entry.dart';

void main() {
  group('JournalRepository', () {
    test('add, update, delete entry', () {
      final repo = JournalRepository();

      final entry = JournalEntry(
        id: '1',
        title: 'Test',
        content: 'Content',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add
      repo.add(entry);
      expect(repo.getAll().length, 1);

      // Update
      final updated = entry.copyWith(title: 'Updated');
      repo.update(updated);
      expect(repo.getAll().first.title, 'Updated');

      // Delete
      repo.delete(entry.id);
      expect(repo.getAll().isEmpty, true);
    });
  });
}