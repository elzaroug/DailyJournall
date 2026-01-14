// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:convert';

import 'dart:html' as html;

import '../models/journal_entry.dart';
import 'journal_backup.dart';

class JournalBackupImpl implements JournalBackup {
  @override
  Future<void> export(List<JournalEntry> items) async {
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'items': items.map((e) => e.toMap()).toList(),
    };

    final bytes = utf8.encode(jsonEncode(payload));
    final blob = html.Blob([bytes], 'application/json');
    final url = html.Url.createObjectUrlFromBlob(blob);

    // ✅ ما عادش فيه متغير a (فـ مافيش unused)
    html.AnchorElement(href: url)
      ..download = 'daily_journal_backup.json'
      ..click();

    html.Url.revokeObjectUrl(url);
  }

  @override
  Future<List<JournalEntry>?> import() async {
    final input = html.FileUploadInputElement()
      ..accept = '.json,application/json';

    input.click();
    await input.onChange.first;

    final file = (input.files?.isNotEmpty == true) ? input.files!.first : null;
    if (file == null) return null;

    final reader = html.FileReader();
    reader.readAsText(file);
    await reader.onLoadEnd.first;

    final text = reader.result as String;
    final decoded = jsonDecode(text) as Map<String, dynamic>;
    final items = (decoded['items'] as List).cast<Map<String, dynamic>>();

    return items.map((m) => JournalEntry.fromJson(m)).toList();
  }
}