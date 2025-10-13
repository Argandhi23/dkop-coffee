import 'dart:async'; // <-- TAMBAHKAN import ini
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Ganti import ini agar sesuai dengan path login_screen Anda
import 'login_screen.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;
  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isSending = false;
  Timer? _timer; // <-- TAMBAHKAN variabel Timer

  @override
  void initState() {
    super.initState();
    // Mulai timer untuk pengecekan berkala
    _timer = Timer.periodic(
      const Duration(seconds: 3), // Cek setiap 3 detik
      (_) => _checkEmailVerified(),
    );
  }

  // Penting: Batalkan timer saat halaman ditutup untuk menghindari memory leak
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// 🔁 Cek status verifikasi dari Firebase secara otomatis
  Future<void> _checkEmailVerified() async {
    // Reload user untuk mendapatkan status terbaru dari server Firebase
    await FirebaseAuth.instance.currentUser?.reload();
    final user = FirebaseAuth.instance.currentUser;

    if (user?.emailVerified ?? false) {
      _timer?.cancel(); // Hentikan timer jika sudah terverifikasi

      // Tampilkan pesan sukses kepada pengguna
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email successfully verified! Please log in.'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
      // Tunggu 1-2 detik agar pengguna sempat membaca pesan
      await Future.delayed(const Duration(seconds: 2));

      // LOGOUT PENGGUNA
      await FirebaseAuth.instance.signOut();
      
      // Arahkan ke LoginScreen dan hapus semua halaman sebelumnya dari tumpukan
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => LoginScreen(controller: PageController())),
          (route) => false,
        );
      }
    }
  }
  
  /// ✉️ Kirim ulang email verifikasi (fungsi ini tidak berubah)
  Future<void> _resendVerificationEmail() async {
    try {
      setState(() => _isSending = true);
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification email sent again!')),
        );
      }
    } catch (e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if(mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // UI tidak perlu diubah, tetap sama
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mark_email_unread_outlined, size: 100, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 24),
                Text('Please Verify Your Email', style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text('We have sent a verification link to:', style: TextStyle(color: Colors.grey[600], fontSize: 16), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(widget.email, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isSending ? null : _resendVerificationEmail,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: _isSending
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Resend Email', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}