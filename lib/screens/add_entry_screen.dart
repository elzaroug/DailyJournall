import 'package:flutter/material.dart';

import '../models/journal_entry.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

class AddEntryScreen extends StatefulWidget {
  final JournalEntry? initialEntry;

  const AddEntryScreen({super.key, this.initialEntry});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  bool get isEditing => widget.initialEntry != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialEntry?.title ?? '');
    _contentController = TextEditingController(text: widget.initialEntry?.content ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveEntry() {
    final now = DateTime.now();
    final base = widget.initialEntry;

    final entry = JournalEntry(
      id: base?.id ?? now.microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      createdAt: base?.createdAt ?? now,
      updatedAt: now,
    );

    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          AppTextField(
            controller: _titleController,
            label: 'Title (optional)',
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AppTextField(
              controller: _contentController,
              label: 'Content',
              expands: true,
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: isEditing ? 'Update Entry' : 'Save Entry',
            onPressed: _saveEntry,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Entry' : 'Add Entry'),
      ),
      body: isEditing
          ? Hero(
              tag: 'entry-${widget.initialEntry!.id}',
              child: Material(color: Colors.transparent, child: body),
            )
          : body,
    );
  }
}