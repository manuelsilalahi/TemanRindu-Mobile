import 'package:flutter/material.dart';
import 'comment_bottom_sheet.dart';
import '../config/api.dart';
class PostCard extends StatelessWidget {
final Map post;
final Map user;
final VoidCallback onDelete;
final VoidCallback onLike;

const PostCard({
  super.key,
  required this.post,
  required this.user,
  required this.onDelete,
  required this.onLike,
});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // FOTO PROFIL
            Row(
              children: [

                ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Image.network(
                    "${Api.baseUrl}/uploads_profil/${post["foto_profil"]}",
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: Color(0xfff4d9ff),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        post["nama"],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        post["tanggal"],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),

                    ],
                  ),
                ),

              ],
            ),

            const SizedBox(height: 15),

            Text(
              post["isi"] ?? "",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 15),

            if (post["foto"] != null &&
                post["foto"].toString().isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  "${Api.baseUrl}/uploads_postingan/${post["foto"]}",
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 15),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [

InkWell(
  onTap: onLike,
  child: Row(
    children: [
      const Icon(
        Icons.favorite_border,
        color: Colors.red,
      ),
      const SizedBox(width: 5),
      Text("${post["jumlah_like"]}"),
    ],
  ),
),

InkWell(
  onTap: () {

    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      builder: (context) {

return CommentBottomSheet(
  postinganId: int.parse(post["id"].toString()),
);

      },

    );

  },

  child: Row(
    children: [
      const Icon(Icons.chat_bubble_outline),
      const SizedBox(width: 5),
      Text("${post["jumlah_komentar"]}"),
    ],
  ),
),

                if (post["user_id"].toString() == user["id"].toString())
                  InkWell(
                    onTap: () {

                      showDialog(
                        context: context,
                        builder: (context) {

                          return AlertDialog(
                            title: const Text("Hapus Postingan"),
                            content: const Text(
                              "Apakah Anda yakin ingin menghapus postingan ini?",
                            ),
                            actions: [

                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text("Batal"),
                              ),

                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  onDelete();
                                },
                                child: const Text("Hapus"),
                              ),

                            ],
                          );

                        },
                      );

                    },
                    child: const Row(
                      children: [
                        Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        SizedBox(width: 5),
                        Text("Hapus"),
                      ],
                    ),
                  ),

              ],
            ),

          ],
        ),
      ),
    );
  }
}