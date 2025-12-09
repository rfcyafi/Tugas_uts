import 'package:flutter/material.dart';
import 'welcome_page.dart'; // Panggil Welcome Page

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),
      // HALAMAN PERTAMA ADALAH WELCOME PAGE (HIJAU)
      home: const WelcomePage(),
    );
  }
}
