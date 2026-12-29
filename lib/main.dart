// ignore_for_file: avoid_print

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:scan_app/screens/splash.dart';
import 'firebase_options.dart';
// import 'test/ads_open.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print('❌ Error loading .env: $e');
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await MobileAds.instance.initialize();
  // AppOpenAdManager().initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        primaryColor: const Color(0xFF14D87A), // Your green
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF14D87A),
          brightness: Brightness.light,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Color(0xFF14D87A), // ✅ Spinner color
        ),
        scaffoldBackgroundColor: const Color(0xFFF7FCF9),
        cardColor: Color(0xFFF7FCF9),
        fontFamily: 'YourCustomFont', // Optional
        useMaterial3: true, // Optional modern Material design
      ),
      home: SplashScreen(),
    );
  }
}
