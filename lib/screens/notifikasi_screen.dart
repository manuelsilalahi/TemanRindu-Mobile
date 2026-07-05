import 'dart:convert';
import '../config/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/session.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {

  List notifikasi = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();

    getNotifikasi();
  }

  Future<void> getNotifikasi() async {

    final response = await http.get(
      Uri.parse(
        "${Api.baseUrl}/api/notifikasi/${Session.user["id"]}",
      ),
    );

    final data = jsonDecode(response.body);

    setState(() {

      notifikasi = data["data"];

      loading = false;

    });

  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FB),

      appBar: AppBar(
        title: const Text("Notifikasi"),
      ),

body: ListView.builder(
  padding: const EdgeInsets.all(15),

  itemCount: notifikasi.length,

  itemBuilder: (context, index) {

    final notif = notifikasi[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 15),

      elevation: 3,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),

      child: Padding(
        padding: const EdgeInsets.all(15),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              width: 55,
              height: 55,

              decoration: const BoxDecoration(
                color: Color(0xFFFFE3EF),
                shape: BoxShape.circle,
              ),

              child: Center(
                child: Text(
                  notif["pesan"].toString().contains("🎁")
                      ? "🎁"
                      : "❤️",
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    notif["pesan"],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    notif["tanggal"],
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                ],
              ),
            ),

          ],
        ),
      ),
    );

  },
),
    );
  }
}