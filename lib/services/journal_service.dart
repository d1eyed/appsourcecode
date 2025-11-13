import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class JournalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseReference _rtdb = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // Get journal entries from Firestore (primary source for UI)
  Stream<QuerySnapshot> getJournalEntries() {
    if (_uid == null) throw Exception('User is not authenticated');
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('journal')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Add a new journal entry to both databases
  Future<void> addJournalEntry(Map<String, String> entry) async {
    if (_uid == null) throw Exception('User is not authenticated');

    // Firestore data with server timestamp
    final firestoreEntry = {
      ...entry,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Add to Firestore and get the generated document ID
    final docRef = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('journal')
        .add(firestoreEntry);

    // Realtime Database data with server timestamp
    final rtdbEntry = {
      ...entry,
      'createdAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
    };

    // Add to Realtime Database using the same ID
    return _rtdb.child('users').child(_uid!).child('journal').child(docRef.id).set(rtdbEntry);
  }

  // Update an existing journal entry in both databases
  Future<void> updateJournalEntry(String entryId, Map<String, String> entry) {
    if (_uid == null) throw Exception('User is not authenticated');

    // Update Firestore
    final firestoreUpdate = _firestore
        .collection('users')
        .doc(_uid)
        .collection('journal')
        .doc(entryId)
        .update({
      ...entry,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Update Realtime Database
    final rtdbUpdate = _rtdb
        .child('users')
        .child(_uid!)
        .child('journal')
        .child(entryId)
        .update({
      ...entry,
      'updatedAt': ServerValue.timestamp,
    });

    return Future.wait([firestoreUpdate, rtdbUpdate]);
  }

  // Delete a journal entry from both databases
  Future<void> deleteJournalEntry(String entryId) {
    if (_uid == null) throw Exception('User is not authenticated');

    // Delete from Firestore
    final firestoreDelete = _firestore
        .collection('users')
        .doc(_uid)
        .collection('journal')
        .doc(entryId)
        .delete();

    // Delete from Realtime Database
    final rtdbDelete = _rtdb.child('users').child(_uid!).child('journal').child(entryId).remove();

    return Future.wait([firestoreDelete, rtdbDelete]);
  }
}
