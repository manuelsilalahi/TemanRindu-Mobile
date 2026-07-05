import 'dart:convert';
import '../config/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/session.dart';
import 'chat_screen.dart';

class MatchSayaScreen extends StatefulWidget {
  const MatchSayaScreen({super.key});

  @override
  State<MatchSayaScreen> createState() => _MatchSayaScreenState();
}

class _MatchSayaScreenState extends State<MatchSayaScreen> {

  bool loading = true;

  List matches = [];

  @override
  void initState() {
    super.initState();
    getMatchSaya();
  }

  Future<void> getMatchSaya() async {

    final response = await http.get(
      Uri.parse(
        "${Api.baseUrl}/api/match-saya/${Session.user["id"]}",
      ),
    );

    final data = jsonDecode(response.body);

    setState(() {
      matches = data["data"];
      loading = false;
    });

  }

  Future<void> hapusMatch(int pasanganId) async {

    final response = await http.post(
      Uri.parse(
        "${Api.baseUrl}/api/hapus-match",
      ),
      body: {
        "user_id": Session.user["id"].toString(),
        "pasangan_id": pasanganId.toString(),
      },
    );

    final data = jsonDecode(response.body);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(data["message"]),
      ),
    );

    if (data["success"] == true) {
      getMatchSaya();
    }

  }

Future<void> transferKoin(
  int penerimaId,
  int jumlah,
) async {

  print("=== TRANSFER KOIN ===");

  final response = await http.post(
    Uri.parse(
      "${Api.baseUrl}/api/transfer-koin",
    ),
    body: {
      "pengirim_id": Session.user["id"].toString(),
      "penerima_id": penerimaId.toString(),
      "jumlah_koin": jumlah.toString(),
    },
  );

  print("STATUS : ${response.statusCode}");
  print("BODY : ${response.body}");
  if (response.statusCode != 200) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Server Error"),
      ),
    );

    return;
  }

  final data = jsonDecode(response.body);

  if (!mounted) return;

  Navigator.pop(context);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(data["message"].toString()),
    ),
  );

}

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFFFF7FB),

      appBar: AppBar(

        title: const Text("Match Saya"),

        centerTitle: true,

        backgroundColor: const Color(0xFFFF4D8D),

        foregroundColor: Colors.white,

      ),

      body: loading

          ? const Center(
              child: CircularProgressIndicator(),
            )

          : matches.isEmpty

              ? const Center(
                  child: Text(
                    "Belum ada pasangan.",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )

              : ListView.builder(

                  padding: const EdgeInsets.all(20),

                  itemCount: matches.length,

                  itemBuilder: (context, index) {

                    final user = matches[index];
                    return Card(

  elevation: 5,

  margin: const EdgeInsets.only(bottom: 20),

  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  ),

  child: Padding(

    padding: const EdgeInsets.all(20),

    child: Column(

      children: [

        CircleAvatar(
          radius: 60,
          backgroundImage: NetworkImage(
            "${Api.baseUrl}/uploads_profil/${user["foto"]}",
          ),
        ),

        const SizedBox(height: 15),

        Text(
          user["nama"],
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        Container(

          width: double.infinity,

          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(

            color: const Color(0xFFFFF7FB),

            borderRadius: BorderRadius.circular(15),

            border: Border.all(
              color: Colors.pink.shade100,
            ),

          ),

          child: Column(

            children: [

              Row(
                children: [
                  const Icon(
                    Icons.cake,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Umur : ${user["umur"]} Tahun",
                    style: const TextStyle(
                      fontSize: 17,
                    ),
                  ),
                ],
              ),

              const Divider(),

              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      "Kota : ${user["kota"]}",
                      style: const TextStyle(
                        fontSize: 17,
                      ),
                    ),
                  ),

                ],
              ),

              const Divider(),

              Row(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const Icon(
                    Icons.description,
                    color: Colors.blue,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      "Bio : ${user["bio"]}",
                      style: const TextStyle(
                        fontSize: 17,
                      ),
                    ),
                  ),

                ],

              ),

            ],

          ),

        ),

        const SizedBox(height: 20),

        SizedBox(

          width: double.infinity,

          height: 50,

          child: ElevatedButton.icon(

            onPressed: () {

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (_) => ChatScreen(
                    user: user,
                  ),

                ),

              );

            },

            style: ElevatedButton.styleFrom(

              backgroundColor: const Color(0xFFFF4D8D),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),

            ),

            icon: const Icon(
              Icons.chat,
              color: Colors.white,
            ),

            label: const Text(

              "CHAT",

              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),

            ),

          ),

        ),
        const SizedBox(height: 12),

SizedBox(

  width: double.infinity,

  height: 50,

  child: ElevatedButton.icon(

    onPressed: () {

      final controller = TextEditingController();

      showDialog(

        context: context,

        builder: (context) {

          return AlertDialog(

            title: const Text(
              "Kirim Koin",
            ),

            content: TextField(

              controller: controller,

              keyboardType: TextInputType.number,

              decoration: const InputDecoration(

                hintText: "Masukkan jumlah koin",

                border: OutlineInputBorder(),

              ),

            ),

            actions: [

              TextButton(

                onPressed: () {

                  Navigator.pop(context);

                },

                child: const Text(
                  "Batal",
                ),

              ),

              ElevatedButton(

                onPressed: () {

                  final jumlah =
                      int.tryParse(controller.text);

                  if (jumlah == null || jumlah <= 0) {

                    ScaffoldMessenger.of(context)
                        .showSnackBar(

                      const SnackBar(

                        content: Text(
                          "Jumlah koin tidak valid",
                        ),

                      ),

                    );

                    return;

                  }

transferKoin(
  int.tryParse(user["id"].toString()) ?? 0,
  jumlah,
);

                },

                style: ElevatedButton.styleFrom(

                  backgroundColor: Colors.orange,

                ),

                child: const Text(

                  "Kirim",

                  style: TextStyle(
                    color: Colors.white,
                  ),

                ),

              ),

            ],

          );

        },

      );

    },

    style: ElevatedButton.styleFrom(

      backgroundColor: Colors.amber,

      shape: RoundedRectangleBorder(

        borderRadius: BorderRadius.circular(12),

      ),

    ),

    icon: const Icon(

      Icons.monetization_on,

      color: Colors.white,

    ),

    label: const Text(

      "KIRIM KOIN",

      style: TextStyle(

        color: Colors.white,

        fontWeight: FontWeight.bold,

      ),

    ),

  ),

),

const SizedBox(height: 12),
SizedBox(
  width: double.infinity,
  height: 50,
  child: ElevatedButton.icon(
    onPressed: () {

      showDialog(
        context: context,
        builder: (context) {

          return AlertDialog(

            title: const Text("Hapus Match"),

            content: const Text(
              "Yakin ingin menghapus pasangan ini?",
            ),

            actions: [

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Batal"),
              ),

              ElevatedButton(
                onPressed: () async {

                  Navigator.pop(context);

                  await hapusMatch(
                    user["id"],
                  );

                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: const Text(
                  "Hapus",
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),

            ],

          );

        },
      );

    },
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.red,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    icon: const Icon(
      Icons.delete,
      color: Colors.white,
    ),
    label: const Text(
      "HAPUS MATCH",
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    ),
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