import 'dart:io';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../main.dart';
import '../../services/auth_service.dart';
import './change_password_screen.dart';
import '../../features/auth/auth_gate.dart';
import './order_history.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _deviceInfo = 'Loading device info...';
  bool _isDarkMode = MyApp.themeNotifier.value == ThemeMode.dark;
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  String _userName = 'Loading name...';
  String _userEmail = 'Loading email...';
  String? _photoURL;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _getDeviceInfo();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // ... (tidak berubah)
    if (_currentUser != null) {
      try {
        DocumentSnapshot userData = await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).get();
        if (userData.exists && mounted) {
          final data = userData.data() as Map<String, dynamic>;
          setState(() {
            _userName = data['name'] ?? 'No Name';
            _userEmail = data['email'] ?? 'No Email';
            _photoURL = data.containsKey('photoURL') ? data['photoURL'] : null;
          });
        }
      } catch (e) { debugPrint("Failed to load user data: $e"); }
    }
  }
  
  Future<void> _changeProfilePicture() async {
    // ... (tidak berubah)
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile == null) return;
    setState(() => _isUploading = true);
    try {
      final file = File(pickedFile.path);
      final ref = FirebaseStorage.instance.ref().child('profile_pictures').child('${_currentUser!.uid}.jpg');
      await ref.putFile(file);
      final downloadURL = await ref.getDownloadURL();
      await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).update({'photoURL': downloadURL});
      if(mounted) {
        setState(() => _photoURL = downloadURL);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile picture updated!'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to upload picture: $e'), backgroundColor: Colors.red));
    } finally {
      if(mounted) setState(() => _isUploading = false);
    }
  }
  
  Future<void> _getDeviceInfo() async {
    // ... (tidak berubah)
    DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    String info;
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfoPlugin.androidInfo;
        info = 'Model: ${androidInfo.model}, OS: Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        info = 'Model: ${iosInfo.name}, OS: iOS ${iosInfo.systemVersion}';
      } else { info = 'Platform not supported.'; }
    } catch (e) { info = 'Failed to get device info.'; }
    if (mounted) setState(() => _deviceInfo = info);
  }
  
  void _showAboutDialog() {
    // ... (tidak berubah)
    showDialog(context: context, builder: (context) => AlertDialog(
      title: const Text('About DKOP Coffee'),
      content: const Text('CREATED BY ARGANDHI.\n\nVersion 1.0.0'),
      actions: [ TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')), ],
    ));
  }
  
  void _logout() async {
    // ... (tidak berubah)
    await authService.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthGate()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (tidak berubah)
    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        children: [
          _buildUserInfoSection(),
          const SizedBox(height: 30),
          _buildSettingsSection(context),
          const SizedBox(height: 30),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildUserInfoSection() {
    // ... (tidak berubah)
    ImageProvider displayImage = (_photoURL != null)
        ? NetworkImage(_photoURL!)
        : const AssetImage('assets/images/logo.png') as ImageProvider;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              GFAvatar(
                size: GFSize.LARGE + 10,
                backgroundImage: displayImage,
                child: _isUploading ? const CircularProgressIndicator() : null,
              ),
              SizedBox(
                height: 30, width: 30,
                child: FloatingActionButton(
                  onPressed: _changeProfilePicture,
                  tooltip: 'Change Picture',
                  mini: true,
                  child: const Icon(Icons.camera_alt, size: 16),
                ),
              )
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(_userEmail, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET INI YANG DIPERBARUI ---
  Widget _buildSettingsSection(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final iconColor = theme.iconTheme.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text("PENGATURAN", style: GoogleFonts.montserrat(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 14)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // --- TAMBAHKAN MENU BARU DI SINI ---
              GFListTile(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrderHistoryPage()));
                },
                title: Text('Riwayat Pesanan', style: TextStyle(color: textColor)),
                avatar: Icon(Icons.history, color: iconColor),
                icon: Icon(Icons.chevron_right, color: iconColor),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              // --- END ---

              GFListTile(
                title: Text('Dark Mode', style: TextStyle(color: textColor)),
                avatar: Icon(Icons.dark_mode_outlined, color: iconColor),
                icon: GFToggle(
                  onChanged: (val) async {
                    setState(() => _isDarkMode = val ?? _isDarkMode);
                    MyApp.themeNotifier.value = (val ?? false) ? ThemeMode.dark : ThemeMode.light;
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('isDarkMode', val ?? false);
                  },
                  value: _isDarkMode, type: GFToggleType.ios,
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              GFListTile(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
                title: Text('Ganti Password', style: TextStyle(color: textColor)),
                avatar: Icon(Icons.lock_outline, color: iconColor),
                icon: Icon(Icons.chevron_right, color: iconColor),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              GFListTile(
                onTap: _showAboutDialog,
                title: Text('Tentang Kami', style: TextStyle(color: textColor)),
                avatar: Icon(Icons.info_outline, color: iconColor),
                icon: Icon(Icons.chevron_right, color: iconColor),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              GFListTile(
                title: Text('Info Perangkat', style: TextStyle(color: textColor)),
                subTitle: Text(_deviceInfo, style: TextStyle(color: textColor?.withOpacity(0.7))),
                avatar: Icon(Icons.phone_android_outlined, color: iconColor),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildLogoutButton() {
    // ... (tidak berubah)
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: GFButton(
        onPressed: _logout,
        text: "Logout",
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        icon: const Icon(Icons.logout, color: Colors.white),
        blockButton: true,
        size: GFSize.LARGE,
        color: Colors.red,
        shape: GFButtonShape.pills,
      ),
    );
  }
}