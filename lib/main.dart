import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/item_provider.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ItemProvider()..load(),
      child: const PinjemApaApp(),
    ),
  );
}

class PinjemApaApp extends StatelessWidget {
  const PinjemApaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pinjem Apa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0B7B69),
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B7B69)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
