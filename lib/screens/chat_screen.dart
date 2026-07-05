import 'dart:convert';
import '../config/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/session.dart';

class ChatScreen extends StatefulWidget {
  final Map user;

  const ChatScreen({
    super.key,
    required this.user,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  bool loading = true;

  List chats = [];

  final TextEditingController pesan = TextEditingController();

  @override
  void initState() {
    super.initState();
    getChat();
  }

  Future<void> getChat() async {

    final response = await http.get(

      Uri.parse(

        "${Api.baseUrl}/api/chat/${Session.user["id"]}/${widget.user["id"]}",

      ),

    );

    final data = jsonDecode(response.body);

    setState(() {

      chats = data["data"];

      loading = false;

    });

  }

  Future<void> kirimChat() async {

    if (pesan.text.isEmpty) return;

    await http.post(

      Uri.parse("${Api.baseUrl}/api/chat"),

      body: {

        "pengirim_id": Session.user["id"].toString(),

        "penerima_id": widget.user["id"].toString(),

        "pesan": pesan.text,

      },

    );

    pesan.clear();

    getChat();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFFFF7FB),

      appBar: AppBar(

        backgroundColor: const Color(0xFFFF4D8D),

        foregroundColor: Colors.white,

        title: Row(

          children: [

            CircleAvatar(

              backgroundImage: NetworkImage(

                "${Api.baseUrl}/uploads_profil/${widget.user["foto"]}",

              ),

            ),

            const SizedBox(width: 10),

            Text(widget.user["nama"]),

          ],

        ),

      ),
            body: Column(

        children: [

          Expanded(

            child: loading

                ? const Center(
                    child: CircularProgressIndicator(),
                  )

                : ListView.builder(

                    padding: const EdgeInsets.all(15),

                    itemCount: chats.length,

                    itemBuilder: (context, index) {

                      final chat = chats[index];

                      bool saya =
                          chat["pengirim_id"] == Session.user["id"];

                      return Align(

                        alignment: saya
                            ? Alignment.centerRight
                            : Alignment.centerLeft,

                        child: Container(

                          margin: const EdgeInsets.only(bottom: 10),

                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10,
                          ),

                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.75,
                          ),

                          decoration: BoxDecoration(

                            color: saya
                                ? const Color(0xFFFF4D8D)
                                : Colors.grey.shade300,

                            borderRadius: BorderRadius.circular(20),

                          ),

                          child: Text(

                            chat["pesan"],

                            style: TextStyle(

                              color: saya
                                  ? Colors.white
                                  : Colors.black,

                              fontSize: 16,

                            ),

                          ),

                        ),

                      );

                    },

                  ),

          ),
                    Container(

            padding: const EdgeInsets.all(10),

            decoration: const BoxDecoration(

              color: Colors.white,

              boxShadow: [

                BoxShadow(

                  color: Colors.black12,

                  blurRadius: 5,

                ),

              ],

            ),

            child: Row(

              children: [

                Expanded(

                  child: TextField(

                    controller: pesan,

                    decoration: InputDecoration(

                      hintText: "Tulis pesan...",

                      filled: true,

                      fillColor: Colors.grey.shade100,

                      border: OutlineInputBorder(

                        borderRadius: BorderRadius.circular(30),

                        borderSide: BorderSide.none,

                      ),

                      contentPadding: const EdgeInsets.symmetric(

                        horizontal: 20,

                        vertical: 10,

                      ),

                    ),

                  ),

                ),

                const SizedBox(width: 10),

                CircleAvatar(

                  radius: 25,

                  backgroundColor: const Color(0xFFFF4D8D),

                  child: IconButton(

                    onPressed: () {

                      kirimChat();

                    },

                    icon: const Icon(

                      Icons.send,

                      color: Colors.white,

                    ),

                  ),

                ),

              ],

            ),

          ),

        ],

      ),

    );

  }

}