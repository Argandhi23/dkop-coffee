import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // INI BAGIAN PENTING: Mendengarkan perubahan status login secara real-time
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Jika data pengguna ada (berhasil login)
        if (snapshot.hasData) {
          // Tampilkan Halaman Utama
          return const HomeScreen();
        } else {
          // Jika tidak ada data (belum login atau sudah logout)
          // Tampilkan Halaman Onboarding
          return const OnboardingScreen();
        }
      },
    );
  }
}