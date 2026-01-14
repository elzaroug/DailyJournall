import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/journal_firestore_service.dart';
import '../models/journal_entry.dart';
import 'add_entry_screen.dart';
import '../theme/theme_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/journal_entry_card.dart';
import '../widgets/confirm_delete_dialog.dart';

class JournalListScreen extends StatefulWidget {
  final ThemeController themeController;

  const JournalListScreen({
    super.key,
    required this.themeController,
  });

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  final _auth = FirebaseAuth.instance;
  final _service = JournalFirestoreService();
  final _db = FirebaseFirestore.instance;

  final TextEditingController _searchController = TextEditingController();

  bool _newestFirst = true;

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) throw Exception('Not logged in');
    return u.uid;
  }

  String get _q => _searchController.text.trim().toLowerCase();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  SnackBar _successSnack(String msg) => SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      );

  SnackBar _errorSnack(String msg) => SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      );


  // Auth
  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  
  // CRUD

  Future<void> _openAdd() async {
    final messenger = ScaffoldMessenger.of(context);

    final entry = await Navigator.push<JournalEntry>(
      context,
      MaterialPageRoute(builder: (_) => const AddEntryScreen()),
    );

    if (entry == null) return;

    try {
      await _service.addEntry(entry);
      if (!mounted) return;
      messenger.showSnackBar(_successSnack('Entry saved ✅'));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(_errorSnack('Error: $e'));
    }
  }

  Future<void> _openEdit(JournalEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);

    final updated = await Navigator.push<JournalEntry>(
      context,
      MaterialPageRoute(builder: (_) => AddEntryScreen(initialEntry: entry)),
    );

    if (updated == null) return;

    try {
      await _service.updateEntry(updated);
      if (!mounted) return;
      messenger.showSnackBar(_successSnack('Entry updated ✅'));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(_errorSnack('Error: $e'));
    }
  }

  Future<void> _deleteEntry(JournalEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);

    final ok = await showConfirmDeleteDialog(
      context,
      title: 'Delete entry?',
      message: 'This action cannot be undone.',
    );

    if (!ok) return;

    try {
      await _service.deleteEntry(entry.id);
      if (!mounted) return;
      messenger.showSnackBar(_successSnack('Entry deleted ✅'));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(_errorSnack('Error: $e'));
    }
  }

  
  // Export / Import
  Future<List<JournalEntry>> _fetchAllEntriesOnce() async {
    final snap = await _db
        .collection('journals')
        .doc(_uid)
        .collection('entries')
        .orderBy('updatedAt', descending: _newestFirst)
        .get();

    return snap.docs.map((d) => JournalEntry.fromMap(d.id, d.data())).toList();
  }

  Future<void> _exportEntries() async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final items = await _fetchAllEntriesOnce();
      final jsonText = jsonEncode(items.map((e) => e.toJson()).toList());

      if (!mounted) return;

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Export JSON'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: SelectableText(jsonText),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: jsonText));
                if (!mounted) return;
                Navigator.pop(context);
                messenger.showSnackBar(_successSnack('Copied to clipboard ✅'));
              },
              child: const Text('Copy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(_errorSnack('Export error: $e'));
    }
  }

  Future<void> _importEntries() async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Import JSON'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Paste JSON list here',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );

    if (ok != true) {
      controller.dispose();
      return;
    }

    try {
      final decoded = jsonDecode(controller.text);

      if (decoded is! List) {
        throw Exception('JSON must be a List');
      }

      final entries = decoded
          .map((e) => JournalEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final batch = _db.batch();
      final col = _db.collection('journals').doc(_uid).collection('entries');

      for (final entry in entries) {
        final doc = col.doc(entry.id);
        batch.set(doc, entry.toMap(), SetOptions(merge: true));
      }

      await batch.commit();
      controller.dispose();

      if (!mounted) return;
      messenger.showSnackBar(_successSnack('Import successful ✅'));
    } catch (e) {
      controller.dispose();
      if (!mounted) return;
      messenger.showSnackBar(_errorSnack('Import failed: $e'));
    }
  }

 
  // UI
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text('Daily Journal'),
            Text(
              'Your notes, synced & safe',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _q.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => _searchController.clear(),
                      ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: _newestFirst ? 'Newest first' : 'Oldest first',
            onPressed: () => setState(() => _newestFirst = !_newestFirst),
            icon: Icon(_newestFirst ? Icons.south : Icons.north),
          ),
          IconButton(
            tooltip: 'Export',
            icon: const Icon(Icons.download),
            onPressed: _exportEntries,
          ),
          IconButton(
            tooltip: 'Import',
            icon: const Icon(Icons.upload),
            onPressed: _importEntries,
          ),
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.themeController.toggle,
            icon: Icon(
              widget.themeController.mode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('New'),
      ),
      body: StreamBuilder<List<JournalEntry>>(
        stream: _service.streamEntries(newestFirst: _newestFirst),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          var items = snap.data ?? [];

          if (_q.isNotEmpty) {
            items = items.where((e) {
              return e.title.toLowerCase().contains(_q) ||
                  e.content.toLowerCase().contains(_q);
            }).toList();
          }

          if (items.isEmpty) {
            return const EmptyState(
              title: 'No entries yet',
              subtitle: 'Tap + to add your first note.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final e = items[i];

              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 220 + (i * 30)),
                curve: Curves.easeOut,
                builder: (context, t, child) {
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, (1 - t) * 10),
                      child: child,
                    ),
                  );
                },
                child: JournalEntryCard(
                  entry: e,
                  onTap: () => _openEdit(e),
                  onDelete: () => _deleteEntry(e),
                ),
              );
            },
          );
        },
      ),
    );
  }
}