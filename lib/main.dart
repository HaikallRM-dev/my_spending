// File path: lib/main.dart

import 'package:flutter/material.dart';
import 'home_page.dart'; // Import fail homepage yang anda buat tadi

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Spending',
      debugShowCheckedModeBanner: false, // Membuang label 'Debug' di penjuru skrin
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const HomePage(), // Menetapkan HomePage sebagai muka depan aplikasi
    );
  }
}