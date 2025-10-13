import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get user => _auth.authStateChanges();

  // 🔹 Registrasi
  Future<User?> signUpWithEmailAndPassword(String name, String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'createdAt': Timestamp.now(),
        });

        // Kirim email verifikasi
        await user.sendEmailVerification();
      }
      return user;
    } on FirebaseAuthException catch (e) {
      debugPrint("Error saat registrasi: ${e.message}");
      throw e;
    }
  }

  // 🔹 Login
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      debugPrint("Error saat login: ${e.message}");
      throw e;
    }
  }

  // 🔹 Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

final AuthService authService = AuthService();
