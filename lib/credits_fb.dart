// lib/credits_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreditsService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> initializeUserCredits() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'credits': 20, // Default free credits for new users
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<int> getCredits() async {
    final user = _auth.currentUser;
    if (user == null) return 0;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    return doc.exists ? doc['credits'] : 0;
  }

  Future<void> deductCredit() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore.collection('users').doc(user.uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;

      final currentCredits = snapshot['credits'];
      if (currentCredits > 0) {
        transaction.update(docRef, {'credits': currentCredits - 1});
      }
    });
  }
}
