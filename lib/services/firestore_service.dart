import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the current user's UID
  String? get _uid => _auth.currentUser?.uid;

  // Get a stream of journal entries for the current user
  Stream<QuerySnapshot> getJournalEntries() {
    if (_uid == null) throw Exception('User is not authenticated');
    return _db
        .collection('users')
        .doc(_uid)
        .collection('journal')
        .orderBy('date', descending: true)
        .snapshots();
  }

  // Add a new journal entry
  Future<void> addJournalEntry(Map<String, dynamic> entry) {
    if (_uid == null) throw Exception('User is not authenticated');
    return _db.collection('users').doc(_uid).collection('journal').add(entry);
  }

  // Update an existing journal entry
  Future<void> updateJournalEntry(String entryId, Map<String, dynamic> entry) {
    if (_uid == null) throw Exception('User is not authenticated');
    return _db
        .collection('users')
        .doc(_uid)
        .collection('journal')
        .doc(entryId)
        .update(entry);
  }

  // Delete a journal entry
  Future<void> deleteJournalEntry(String entryId) {
    if (_uid == null) throw Exception('User is not authenticated');
    return _db
        .collection('users')
        .doc(_uid)
        .collection('journal')
        .doc(entryId)
        .delete();
  }
}
