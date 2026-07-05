import 'package:flutter/material.dart';
import '../config/api.dart';
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pengaturan"),
        backgroundColor: const Color(0xFFFF4D8D),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          "Halaman Pengaturan",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}