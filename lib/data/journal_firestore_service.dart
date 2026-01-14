import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/journal_entry.dart';

class JournalFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) throw Exception('Not logged in');
    return u.uid;
  }

  CollectionReference<Map<String, dynamic>> get _col => _db
      .collection('journals')
      .doc(_uid)
      .collection('entries');

  Stream<List<JournalEntry>> streamEntries({required bool newestFirst}) {
    return _col
        .orderBy('updatedAt', descending: newestFirst)
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) {
        final data = d.data();

        final createdAtTs = data['createdAt'] as Timestamp?;
        final updatedAtTs = data['updatedAt'] as Timestamp?;

        return JournalEntry(
          id: d.id,
          title: (data['title'] ?? '') as String,
          content: (data['content'] ?? '') as String,
          createdAt: createdAtTs?.toDate() ?? DateTime.now(),
          updatedAt: updatedAtTs?.toDate() ?? DateTime.now(),
        );
      }).toList();
    });
  }

  Future<void> addEntry(JournalEntry entry) async {
    await _col.doc(entry.id).set({
      'title': entry.title,
      'content': entry.content,
      'createdAt': Timestamp.fromDate(entry.createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateEntry(JournalEntry entry) async {
    await _col.doc(entry.id).update({
      'title': entry.title,
      'content': entry.content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteEntry(String id) async {
    await _col.doc(id).delete();
  }
}