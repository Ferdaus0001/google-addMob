
import 'package:flutter/material.dart';
import 'package:google_admob/presentation/all_button_screen.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Google Mobile Ads
  try {
    await MobileAds.instance.initialize();
    print("✓ Google Mobile Ads initialized");
  } catch (e) {
    print("⚠ Warning: Could not initialize Mobile Ads: $e");
  }

  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home:   AllButtonScreen(),
    );
  }
}
