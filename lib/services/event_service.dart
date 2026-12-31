import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event.dart';

class EventService {
  final _events = FirebaseFirestore.instance.collection('events');

  Stream<List<Event>> watchAll() => _events
      .orderBy('startAt')
      .snapshots()
      .map((s) => s.docs.map(Event.fromDoc).toList());

  Stream<Event?> watch(String id) => _events
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Event.fromDoc(d) : null);

  Future<Event> fetch(String id) async => Event.fromDoc(await _events.doc(id).get());

  Future<void> save(String? id, Map<String, dynamic> data) => id == null
      ? _events.add({...data, 'rsvpCount': 0})
      : _events.doc(id).update(data);

  Future<void> delete(String id) => _events.doc(id).delete();
}
