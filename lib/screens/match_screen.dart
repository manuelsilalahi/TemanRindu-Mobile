import 'dart:convert';
import '../config/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/session.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  bool loading = true;

  List users = [];

  @override
  void initState() {
    super.initState();
    getMatch();
  }

  Future<void> getMatch() async {
    final response = await http.get(
      Uri.parse(
        "${Api.baseUrl}/api/match/${Session.user["id"]}",
      ),
    );

    final data = jsonDecode(response.body);

    setState(() {
      users = data["data"];
      loading = false;
    });
  }

Future<void> matchUser(int pasanganId) async {

  print("USER LOGIN : ${Session.user["id"]}");
  print("PASANGAN : $pasanganId");

  final response = await http.post(
    Uri.parse("${Api.baseUrl}/api/match"),
    body: {
      "user_id": Session.user["id"].toString(),
      "pasangan_id": pasanganId.toString(),
    },
  );

  print("STATUS : ${response.statusCode}");
  print("BODY : ${response.body}");

  final data = jsonDecode(response.body);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(data["message"]),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FB),
      appBar: AppBar(
        title: const Text("Temukan Pasangan"),
        centerTitle: true,
        backgroundColor: const Color(0xFFFF4D8D),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 25),
                  elevation: 6,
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
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            "❤️ ${user["kecocokan"]}% Cocok",
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.pink.shade100,
                            ),
                            borderRadius: BorderRadius.circular(15),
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
                                    ),
                                  ),
                                ],
                              ),

                              const Divider(),

                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.description,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      "Bio : ${user["bio"]}",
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

  print("TOMBOL MATCH DITEKAN");

  matchUser(user["id"]);

},
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFFF4D8D),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(
                              Icons.favorite,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "MATCH",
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