import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api.dart';
import '../services/session.dart';

class CommentBottomSheet extends StatefulWidget {
  final int postinganId;

  const CommentBottomSheet({
    super.key,
    required this.postinganId,
  });

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> {
  List komentar = [];

  bool loading = true;

  final TextEditingController komentarController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    getKomentar();
  }

  Future<void> getKomentar() async {
    final response = await http.get(
      Uri.parse(
        "${Api.baseUrl}/api/komentar/${widget.postinganId}",
      ),
    );

    final data = jsonDecode(response.body);

    setState(() {
      komentar = data["komentar"];
      loading = false;
    });
  }

  Future<void> kirimKomentar() async {

    if (komentarController.text.trim().isEmpty) {
      return;
    }

    final response = await http.post(

      Uri.parse("${Api.baseUrl}/api/komentar"),

      body: {

        "postingan_id": widget.postinganId.toString(),

        "user_id": Session.user["id"].toString(),

        "isi": komentarController.text,

      },

    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {

      komentarController.clear();

      getKomentar();

    }

  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(20),

      child: Column(
        children: [

          Container(
            width: 60,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(20),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Komentar",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : ListView.builder(
                    itemCount: komentar.length,
                    itemBuilder: (context, index) {

                      final item = komentar[index];

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(
                            "${Api.baseUrl}/uploads_profil/${item["foto_profil"]}",
                          ),
                        ),
                        title: Text(item["nama"]),
                        subtitle: Text(item["isi"]),
                      );
                    },
                  ),
          ),

          Row(
            children: [

              Expanded(
                child: TextField(
                  controller: komentarController,
                  decoration: InputDecoration(
                    hintText: "Tulis komentar...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              IconButton(
                onPressed: kirimKomentar,
                icon: const Icon(
                  Icons.send,
                  color: Colors.pink,
                  size: 30,
                ),
              ),

            ],
          ),

        ],
      ),
    );
  }
}