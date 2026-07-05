import 'dart:convert';
import '../config/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/session.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {

  bool loading = true;

  List chats = [];

  @override
  void initState() {
    super.initState();

    getChatList();
  }

  Future<void> getChatList() async {

    final response = await http.get(

      Uri.parse(

        "${Api.baseUrl}/api/chat-list/${Session.user["id"]}",

      ),

    );

    final data = jsonDecode(response.body);

    setState(() {

      chats = data["data"];

      loading = false;

    });

  }
    @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFFFF7FB),

      appBar: AppBar(

        title: const Text("Pesan Saya"),

        centerTitle: true,

        backgroundColor: const Color(0xFFFF4D8D),

        foregroundColor: Colors.white,

      ),

      body: loading

          ? const Center(

              child: CircularProgressIndicator(),

            )

          : ListView.builder(

              itemCount: chats.length,

              padding: const EdgeInsets.all(15),

              itemBuilder: (context,index){

                final user = chats[index];

                return Card(

                  margin: const EdgeInsets.only(bottom:15),

                  elevation: 4,

                  shape: RoundedRectangleBorder(

                    borderRadius: BorderRadius.circular(18),

                  ),

                  child: InkWell(

                    borderRadius: BorderRadius.circular(18),

                    onTap: () {

                      Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (_) => ChatScreen(

                            user: user,

                          ),

                        ),

                      );

                    },

                    child: Padding(

                      padding: const EdgeInsets.all(15),

                      child: Row(

                        children: [

                          CircleAvatar(

                            radius: 35,

                            backgroundImage: NetworkImage(

         "${Api.baseUrl}/uploads_profil/${user["foto"]}",

                            ),

                          ),

                          const SizedBox(width:15),

                          Expanded(

                            child: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [

                                Text(

                                  user["nama"],

                                  style: const TextStyle(

                                    fontSize:20,

                                    fontWeight: FontWeight.bold,

                                  ),

                                ),

                                const SizedBox(height:5),

                                Text(

                                  user["pesan"],

                                  maxLines:1,

                                  overflow: TextOverflow.ellipsis,

                                  style: const TextStyle(

                                    color: Colors.grey,

                                  ),

                                ),

                              ],

                            ),

                          ),

                          const SizedBox(width:10),

                          Text(

                            user["waktu"]
                                .toString()
                                .substring(11,16),

                            style: const TextStyle(

                              color: Colors.grey,

                            ),

                          ),

                        ],

                      ),

                    ),

                  ),

                );

              },

            ),

    );

  }

}