import 'package:cloud_firestore/cloud_firestore.dart';

const eventCategories = ['Talk', 'Class', 'Charity', 'Community'];

class Event {
  Event.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc)
      : id = doc.id,
        title = doc.data()?['title'] as String? ?? '',
        description = doc.data()?['description'] as String? ?? '',
        category = doc.data()?['category'] as String? ?? 'Community',
        venue = doc.data()?['venue'] as String? ?? '',
        startAt = (doc.data()?['startAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        capacity = doc.data()?['capacity'] as int? ?? 0,
        rsvpCount = doc.data()?['rsvpCount'] as int? ?? 0,
        poster = doc.data()?['poster'] as Blob?;

  final String id, title, description, category, venue;
  final DateTime startAt;
  final int capacity, rsvpCount;
  final Blob? poster;
}
