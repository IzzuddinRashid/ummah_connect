import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RsvpService {
  final _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> _rsvp(String eventId) =>
      _db.collection('rsvps').doc('${eventId}_$_uid');

  Stream<bool> isGoing(String eventId) =>
      _rsvp(eventId).snapshots().map((d) => d.exists);

  Stream<List<String>> myEventIds() => _db
      .collection('rsvps')
      .where('userId', isEqualTo: _uid)
      .snapshots()
      .map((s) => s.docs.map((d) => d['eventId'] as String).toList());

  Future<String> join(String eventId) {
    final eventRef = _db.collection('events').doc(eventId);
    final rsvpRef = _rsvp(eventId);
    return _db.runTransaction((tx) async {
      final rsvp = await tx.get(rsvpRef);
      final event = await tx.get(eventRef);
      if (rsvp.exists) return 'You already joined';
      if (!event.exists) return 'Event no longer exists';
      final count = event.data()!['rsvpCount'] as int;
      if (count >= (event.data()!['capacity'] as int)) return 'Event is full';
      tx.set(rsvpRef, {
        'eventId': eventId,
        'userId': _uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(eventRef, {'rsvpCount': count + 1});
      return 'RSVP confirmed';
    });
  }

  Future<String> cancel(String eventId) {
    final eventRef = _db.collection('events').doc(eventId);
    final rsvpRef = _rsvp(eventId);
    return _db.runTransaction((tx) async {
      final rsvp = await tx.get(rsvpRef);
      final event = await tx.get(eventRef);
      if (!rsvp.exists) return 'No RSVP to cancel';
      tx.delete(rsvpRef);
      if (event.exists) {
        tx.update(eventRef, {'rsvpCount': (event.data()!['rsvpCount'] as int) - 1});
      }
      return 'RSVP cancelled';
    });
  }
}
