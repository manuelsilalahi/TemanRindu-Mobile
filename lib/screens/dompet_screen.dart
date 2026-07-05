import 'dart:convert';
import '../config/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/session.dart';

class DompetScreen extends StatefulWidget {
  const DompetScreen({super.key});

  @override
  State<DompetScreen> createState() => _DompetScreenState();
}

class _DompetScreenState extends State<DompetScreen> {
  bool loading = true;

  int saldo = 0;
List riwayat = [];
  @override
  void initState() {
    super.initState();
    getDompet();
  }

  Future<void> getDompet() async {
    final response = await http.get(
      Uri.parse(
        "${Api.baseUrl}/api/dompet/${Session.user["id"]}",
      ),
    );

    final data = jsonDecode(response.body);

setState(() {

  saldo = int.tryParse(data["saldo"].toString()) ?? 0;

  riwayat = data["riwayat"];

  loading = false;

});
  }
  Future<void> topup(int jumlah) async {

  final response = await http.post(
    Uri.parse(
      "${Api.baseUrl}/api/topup",
    ),
    body: {
      "user_id": Session.user["id"].toString(),
      "jumlah": jumlah.toString(),
    },
  );

  final data = jsonDecode(response.body);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        data["message"] ?? "Top Up berhasil",
      ),
    ),
  );

  getDompet();
}

  String formatSaldo(int angka) {
    return angka.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ".",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FB),
      appBar: AppBar(
        title: const Text("Dompet Saya"),
        centerTitle: true,
        backgroundColor: const Color(0xFFFF4D8D),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  //================== CARD SALDO ==================

Card(
  elevation: 6,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(25),
  ),
  child: Padding(
    padding: const EdgeInsets.all(25),
    child: Column(
      children: [

        const Icon(
          Icons.account_balance_wallet,
          size: 60,
          color: Colors.orange,
        ),

        const SizedBox(height: 15),

        const Text(
          "Dompet Koin",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 25),

        Text(
          formatSaldo(saldo),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          "Saldo koin yang Anda miliki",
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),

      ],
    ),
  ),
),

const SizedBox(height: 30),

//================== TOP UP ==================

const Align(
  alignment: Alignment.centerLeft,
  child: Text(
    "Top Up Saldo",
    style: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),
  ),
),

const SizedBox(height: 15),

Wrap(
  spacing: 10,
  runSpacing: 10,
  children: [

    ElevatedButton(
      onPressed: () {
        topup(500000);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
      ),
      child: const Text(
        "+500.000",
        style: TextStyle(color: Colors.white),
      ),
    ),

    ElevatedButton(
      onPressed: () {
        topup(5000000);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
      ),
      child: const Text(
        "+5.000.000",
        style: TextStyle(color: Colors.white),
      ),
    ),

    ElevatedButton(
      onPressed: () {
        topup(20000000);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
      ),
      child: const Text(
        "+20.000.000",
        style: TextStyle(color: Colors.white),
      ),
    ),

    ElevatedButton(
      onPressed: () {
        topup(50000000);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
      ),
      child: const Text(
        "+50.000.000",
        style: TextStyle(color: Colors.white),
      ),
    ),

  ],
),

const SizedBox(height: 35),
//================== RIWAYAT ==================

const Align(
  alignment: Alignment.centerLeft,
  child: Text(
    "Riwayat Transaksi",
    style: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),
  ),
),

const SizedBox(height: 15),

riwayat.isEmpty
    ? Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [

              Icon(
                Icons.history,
                color: Colors.orange,
              ),

              SizedBox(width: 15),

              Expanded(
                child: Text(
                  "Belum ada riwayat transaksi.",
                ),
              ),

            ],
          ),
        ),
      )
    : Column(
        children: riwayat.map((item) {

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(

              leading: const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(
                  Icons.send,
                  color: Colors.white,
                ),
              ),

              title: Text(
                "Kirim ke ${item["nama_penerima"]}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: Text(item["tanggal"]),

              trailing: Text(
                "- ${formatSaldo(item["jumlah_koin"])}",
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),

            ),
          );

        }).toList(),
      ),

const SizedBox(height: 30),

                ],
              ),
            ),
    );
  }
}