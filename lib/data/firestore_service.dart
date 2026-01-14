import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _entriesCol =>
      _db.collection('journals').doc(_uid).collection('entries');

  
  Stream<QuerySnapshot<Map<String, dynamic>>> streamEntries() {
    return _entriesCol.orderBy('updatedAt', descending: true).snapshots();
  }

  
  Future<void> addEntry({
    required String title,
    required String content,
  }) async {
    final now = FieldValue.serverTimestamp();
    await _entriesCol.add({
      'title': title,
      'content': content,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  
  Future<void> updateEntry({
    required String id,
    required String title,
    required String content,
  }) async {
    await _entriesCol.doc(id).update({
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }


  Future<void> deleteEntry(String id) async {
    await _entriesCol.doc(id).delete();
  }
}