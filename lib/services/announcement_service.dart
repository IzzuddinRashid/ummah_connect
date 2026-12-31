import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AnnouncementService {
  final _items = FirebaseFirestore.instance.collection('announcements');

  Stream<QuerySnapshot<Map<String, dynamic>>> watch() =>
      _items.orderBy('createdAt', descending: true).snapshots();

  Future<void> post(String title, String body) => _items.add({
        'title': title,
        'body': body,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': FirebaseAuth.instance.currentUser!.uid,
      });

  Future<void> delete(String id) => _items.doc(id).delete();
}
