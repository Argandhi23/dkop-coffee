import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../main.dart';
import '../services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _deviceInfo = 'Memuat info perangkat...';
  bool _isDarkMode = MyApp.themeNotifier.value == ThemeMode.dark;
  
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  String _userName = 'Memuat nama...';
  String _userEmail = 'Memuat email...';

  @override
  void initState() {
    super.initState();
    _getDeviceInfo();
    _loadUserData();
  }

  // Fungsi untuk memuat nama dan email dari Firebase
  Future<void> _loadUserData() async {
    if (_currentUser != null) {
      try {
        DocumentSnapshot userData = await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).get();
        if (userData.exists && mounted) {
          setState(() {
            _userName = userData['name'];
            _userEmail = userData['email'];
          });
        }
      } catch (e) {
        debugPrint("Gagal memuat data pengguna: $e");
        if(mounted) {
          setState(() {
            _userName = "Pengguna Baru";
            _userEmail = _currentUser?.email ?? 'Email tidak ditemukan';
          });
        }
      }
    }
  }

  Future<void> _getDeviceInfo() async {
    DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    String info;
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfoPlugin.androidInfo;
        info = 'Model: ${androidInfo.model}, Versi OS: Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        info = 'Model: ${iosInfo.name}, Versi OS: iOS ${iosInfo.systemVersion}';
      } else {
        info = 'Platform tidak didukung.';
      }
    } catch (e) {
      info = 'Gagal mendapatkan info perangkat.';
    }
    
    if (mounted) {
      setState(() {
        _deviceInfo = info;
      });
    }
  }
  
  // Fungsi logout yang memanggil authService
  void _logout() async {
    await authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final iconColor = theme.iconTheme.color;

    return Scaffold(
      appBar: AppBar(
        title: Text('Profil Saya', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Bagian Info Pengguna (Avatar, Nama, Email)
          Center(
            child: Column(
              children: [
                const GFAvatar(
                  size: GFSize.LARGE,
                  backgroundImage: AssetImage('assets/images/logo.png'), 
                ),
                const SizedBox(height: 16),
                Text(
                  _userName, // Data nama dari Firebase
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  _userEmail, // Data email dari Firebase
                  style: TextStyle(color: textColor?.withOpacity(0.7)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Daftar Menu Pengaturan
          const Divider(),
          GFListTile(
            title: Text('Mode Gelap', style: TextStyle(color: textColor)),
            subTitle: Text('Aktifkan untuk tampilan malam hari.', style: TextStyle(color: textColor?.withOpacity(0.7))),
            avatar: Icon(Icons.dark_mode_outlined, color: iconColor),
            icon: GFToggle(
              onChanged: (val) async {
                if (val == null) return;
                setState(() => _isDarkMode = val);
                MyApp.themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('isDarkMode', val);
              },
              value: _isDarkMode,
              type: GFToggleType.ios,
            ),
          ),
          const Divider(),
          GFListTile(
            title: Text('Info Perangkat', style: TextStyle(color: textColor)),
            subTitle: Text(_deviceInfo, style: TextStyle(color: textColor?.withOpacity(0.7))),
            avatar: Icon(Icons.phone_android_outlined, color: iconColor),
          ),
          const Divider(),
          
          const SizedBox(height: 40),

          // Tombol Logout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GFButton(
              onPressed: _logout,
              text: "Keluar Akun",
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
              icon: const Icon(Icons.logout, color: Colors.white),
              blockButton: true,
              size: GFSize.LARGE,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}

