import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_gate.dart';
import 'services/cart_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await cartService.loadCart();
  
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;
  
  runApp(MyApp(isDarkMode: isDarkMode));
}

class MyApp extends StatefulWidget {
  final bool isDarkMode;
  const MyApp({super.key, required this.isDarkMode});

  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    MyApp.themeNotifier.value =
        widget.isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  @override
  Widget build(BuildContext context) {
    // Definisikan warna dasar
    const Color lightPrimary = Color(0xFF009688); // Hijau Emerald untuk mode terang

    // DIUBAH: Gunakan varian hijau yang lebih cerah untuk mode gelap
    const Color darkPrimary = Color(0xFF4DB6AC); // Teal 300, lebih cerah dan tidak "buluk"

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: MyApp.themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'DKOP Coffee',
          
          // Tema untuk mode terang
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: lightPrimary,
              primary: lightPrimary,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),

          // Tema untuk mode gelap
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            // DIUBAH: Gunakan warna primer yang lebih cerah di sini
            colorScheme: ColorScheme.fromSeed(
              seedColor: darkPrimary,
              primary: darkPrimary,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),

          themeMode: currentMode,
          home: const AuthGate(),
        );
      },
    );
  }
}

