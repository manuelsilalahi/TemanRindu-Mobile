import 'package:flutter/material.dart';
import '../config/api.dart';
class GaleriScreen extends StatelessWidget {
  const GaleriScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Galeri"),
        backgroundColor: const Color(0xFFFF4D8D),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          "Halaman Galeri",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}