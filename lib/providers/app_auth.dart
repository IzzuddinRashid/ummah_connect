import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AppAuth extends ChangeNotifier {
  AppAuth() {
    _authSub = _auth.authStateChanges().listen(_onUser);
  }

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  late final StreamSubscription<User?> _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  User? user;
  String name = '';
  String role = 'member';

  bool get isLoggedIn => user != null;
  bool get isOrganizer => role == 'organizer';

  void _onUser(User? newUser) {
    _profileSub?.cancel();
    user = newUser;
    name = '';
    role = 'member';
    if (newUser != null) {
      _profileSub = _db.collection('users').doc(newUser.uid).snapshots().listen(
        (doc) {
          name = doc.data()?['name'] as String? ?? '';
          role = doc.data()?['role'] as String? ?? 'member';
          notifyListeners();
        },
        onError: (Object e) => debugPrint('Profile error: $e'),
      );
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String fullName, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      await _db.collection('users').doc(result.user!.uid).set({
        'name': fullName,
        'email': email,
        'role': 'member',
      });
    } catch (_) {
      // Do not leave an account without a profile.
      await result.user!.delete();
      rethrow;
    }
  }

  Future<void> logout() => _auth.signOut();

  @override
  void dispose() {
    _authSub.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
