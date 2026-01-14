import '../models/journal_entry.dart';

abstract class JournalBackup {
  Future<void> export(List<JournalEntry> items);
  Future<List<JournalEntry>?> import();
}