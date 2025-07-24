import 'package:flutter/material.dart';
import 'package:memory_apk/pages/home_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomePage(),
        // Tambahkan route lain di sini jika perlu, contoh:
        // '/edit': (context) => const EditNotePage(),
      },
    );
  }
}
