import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RtdbService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the current user's UID
  String? get _uid => _auth.currentUser?.uid;

  // Get a stream of journal entries for the current user
  Stream<DatabaseEvent> getJournalEntries() {
    if (_uid == null) throw Exception('User is not authenticated');
    return _dbRef.child('users').child(_uid!).child('journal').onValue;
  }

  // Add a new journal entry
  Future<void> addJournalEntry(Map<String, dynamic> entry) {
    if (_uid == null) throw Exception('User is not authenticated');
    final newEntryRef = _dbRef.child('users').child(_uid!).child('journal').push();
    entry['createdAt'] = ServerValue.timestamp;
    entry['updatedAt'] = ServerValue.timestamp;
    return newEntryRef.set(entry);
  }

  // Update an existing journal entry
  Future<void> updateJournalEntry(String entryId, Map<String, dynamic> entry) {
    if (_uid == null) throw Exception('User is not authenticated');
    entry['updatedAt'] = ServerValue.timestamp;
    return _dbRef
        .child('users')
        .child(_uid!)
        .child('journal')
        .child(entryId)
        .update(entry);
  }

  // Delete a journal entry
  Future<void> deleteJournalEntry(String entryId) {
    if (_uid == null) throw Exception('User is not authenticated');
    return _dbRef
        .child('users')
        .child(_uid!)
        .child('journal')
        .child(entryId)
        .remove();
  }
}
