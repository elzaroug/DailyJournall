import '../models/journal_entry.dart';
import 'journal_backup.dart';

class JournalBackupImpl implements JournalBackup {
  @override
  Future<void> export(List<JournalEntry> items) async {
    throw UnsupportedError('Export is supported on Web only in this setup.');
  }

  @override
  Future<List<JournalEntry>?> import() async {
    throw UnsupportedError('Import is supported on Web only in this setup.');
  }
}