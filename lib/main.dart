import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'screens/journal_list_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Offline persistence (Firestore cache)
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeController _themeController = ThemeController();

  Future<bool> _isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('logged_in') ?? false;
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) {
        return FutureBuilder<bool>(
          future: _isLoggedIn(),
          builder: (context, snap) {
            final logged = snap.data ?? false;

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Daily Journal',
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: _themeController.mode,
              routes: {
                '/login': (_) => LoginScreen(themeController: _themeController),
                '/home': (_) => JournalListScreen(themeController: _themeController),
              },
              home: snap.connectionState != ConnectionState.done
                  ? const Scaffold(body: Center(child: CircularProgressIndicator()))
                  : (logged
                      ? JournalListScreen(themeController: _themeController)
                      : LoginScreen(themeController: _themeController)),
            );
          },
        );
      },
    );
  }
}