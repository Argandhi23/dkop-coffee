import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Pastikan path import ini benar sesuai struktur folder Anda
import 'screens/onboarding_screen.dart';
import 'screens/verify_email_screen.dart';
import '../../home/screens/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        // Jika pengguna ada (sudah login)
        if (snapshot.hasData) {
          final user = snapshot.data!;
          
          // Cek apakah email sudah diverifikasi atau belum
          if (user.emailVerified) {
            // ✅ SUDAH DIVERIFIKASI -> Masuk ke Home Screen
            return const HomeScreen();
          } else {
            // ❌ BELUM DIVERIFIKASI -> Tetap di halaman verifikasi
            return VerifyEmailScreen(email: user.email ?? '');
          }
        }

        // Jika tidak ada pengguna (belum login) -> Arahkan ke Onboarding/Login
        return const OnboardingScreen();
      },
    );
  }
}