import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatAuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  User? get currentUser => _auth.currentUser;

  // Sign Up Logic
  Future<String?> signUp(String email, String password, String displayName) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update the display name in Firebase Auth
      await credential.user?.updateDisplayName(displayName);

      // Create a corresponding user document in Firestore
      await _createUserDocument(credential.user!, displayName);

      notifyListeners();
      return null; // null indicates success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign-up failed. Please try again.';
    }
  }

  // Sign In Logic
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign-in failed. Please check your credentials.';
    }
  }

  // Sign Out Logic
  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  // Helper function to save the user to the database
  Future<void> _createUserDocument(User user, String displayName) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'displayName': displayName,
      'email': user.email,
      'photoUrl': null,
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}