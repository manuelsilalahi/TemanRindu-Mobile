import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'notifikasi_screen.dart';
import '../services/session.dart';
import '../widgets/post_card.dart';
import 'splash_screen.dart';
import 'dart:io';
import '../config/api.dart';
import 'chat_list_screen.dart';
import 'match_screen.dart';
import 'dompet_screen.dart';
import 'profil_screen.dart';
import 'match_saya_screen.dart';
import 'package:image_picker/image_picker.dart';
class DashboardScreen extends StatefulWidget {

  final Map userLogin;

  const DashboardScreen({
    super.key,
    required this.userLogin,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

late Map userLogin;

Map user = {};

List postingan = [];

bool loading = true;

final TextEditingController postinganController = TextEditingController();
File? selectedImage;

final ImagePicker picker = ImagePicker();
@override
void initState() {
  super.initState();

  userLogin = widget.userLogin;

  print(userLogin);

  getDashboard();
}

Future<void> getDashboard() async {

  print("GET DASHBOARD MULAI");

  final response = await http.post(

    Uri.parse("${Api.baseUrl}/api/dashboard"),

    body: {

      "user_id": Session.user["id"].toString(),

    },

  );

  print(response.body);

  final data = jsonDecode(response.body);

  setState(() {

    user = data["user"];

    postingan = data["postingan"];

    loading = false;

  });

}

Future<void> hapusPostingan(int id) async {

  final response = await http.delete(
    Uri.parse("${Api.baseUrl}/api/postingan/$id"),
  );

  final data = jsonDecode(response.body);

if (data["success"] == true) {

  await getDashboard();

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Postingan berhasil dihapus"),
    ),
  );

}else {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(data["message"]),
      ),
    );

  }
}

// ================= LIKE =================

Future<void> likePostingan(int id) async {

  final response = await http.post(

    Uri.parse("${Api.baseUrl}/api/like"),

    body: {

      "user_id": user["id"].toString(),
      "postingan_id": id.toString(),

    },

  );

  print("================================");
  print("LIKE STATUS : ${response.statusCode}");
  print("LIKE RESPONSE : ${response.body}");
  print("================================");

  final data = jsonDecode(response.body);

  if (data["success"] == true) {

    getDashboard();

  } else {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(data["message"]),
      ),

    );

  }

}

Future<void> pilihFoto() async {

  final XFile? image = await picker.pickImage(
    source: ImageSource.gallery,
  );

  if (image != null) {
    setState(() {
      selectedImage = File(image.path);
    });
  }
}
Future<void> buatPostingan() async {

  var request = http.MultipartRequest(
    "POST",
    Uri.parse("${Api.baseUrl}/api/postingan"),
  );

  request.fields["user_id"] = Session.user["id"].toString();
  request.fields["isi"] = postinganController.text;

  if (selectedImage != null) {
    request.files.add(
      await http.MultipartFile.fromPath(
        "foto",
        selectedImage!.path,
      ),
    );
  }

  var response = await request.send();

  var responseBody = await response.stream.bytesToString();

  print(responseBody);

  postinganController.clear();

  setState(() {
    selectedImage = null;
  });

  getDashboard();
}

Future<void> logout() async {

  Session.user = {};

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) => const SplashScreen(),
    ),
    (route) => false,
  );

}

// ================= BUILD =================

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
      backgroundColor: const Color(0xfff5f5f5),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              //================ NAVBAR =================

Container(
  color: Colors.white,
  padding: const EdgeInsets.symmetric(
    horizontal: 15,
    vertical: 12,
  ),

  child: Row(
    children: [

      Image.asset(
        "assets/images/logo.png",
        width: 45,
      ),

      const SizedBox(width: 10),

      const Expanded(
        child: Text(
          "Teman Rindu",
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFFF4D8D),
          ),
        ),
      ),

GestureDetector(
  onTap: () {
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const NotificationScreen(),
  ),
);

  },
  child: Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: Colors.amber,
      borderRadius: BorderRadius.circular(25),
    ),
    child: const Icon(
      Icons.notifications,
      color: Colors.black,
    ),
  ),
),

      const SizedBox(width: 10),

GestureDetector(
  onTap: logout,
  child: Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      border: Border.all(color: Colors.red),
      borderRadius: BorderRadius.circular(25),
    ),
    child: const Icon(
      Icons.logout,
      color: Colors.red,
    ),
  ),
),

    ],
  ),
),

const SizedBox(height: 20),

              //================ MENU =================

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  children: [

                    Row(
                      children: [

Expanded(
  child: GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const MatchScreen(),
        ),
      );
    },
    child: _menu(
      Icons.favorite,
      "Match",
    ),
  ),
),

                        const SizedBox(width: 15),

Expanded(
  child: GestureDetector(
    onTap: () {

      Navigator.push(

        context,

        MaterialPageRoute(

          builder: (_) => const ChatListScreen(),

        ),

      );

    },
    child: _menu(
      Icons.chat,
      "Chat",
    ),
  ),
),

                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [

Expanded(
  child: GestureDetector(
onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MatchSayaScreen(),
    ),
  );
},
    child: _menu(
      Icons.people,
      "Match Saya",
    ),
  ),
),

                        const SizedBox(width: 15),

Expanded(
  child: GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfilScreen(),
        ),
      );
    },
    child: _menu(
      Icons.person,
      "Profil",
    ),
  ),
),

                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [

Expanded(
  child: GestureDetector(
    onTap: () {

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DompetScreen(),
        ),
      );

    },
    child: _menu(
      Icons.account_balance_wallet,
      "Dompet",
    ),
  ),
),

                        const Expanded(
                          child: SizedBox(),
                        ),

                      ],
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 20),

              //================ HERO =================

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),

                padding: const EdgeInsets.all(25),

                decoration: BoxDecoration(
                  color: const Color(0xFFFF4D8D),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

Text(
  "Halo, ${user["nama"]} ",
  style: const TextStyle(
    color: Colors.white,
    fontSize: 30,
    fontWeight: FontWeight.bold,
  ),
),

                    SizedBox(height: 10),

                    Text(
                      "Temukan teman baru dan mulai percakapan hari ini.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 30),
              Container(
  margin: const EdgeInsets.symmetric(horizontal: 15),
  padding: const EdgeInsets.all(20),

  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    boxShadow: [
      BoxShadow(
        color: Colors.grey.shade200,
        blurRadius: 10,
      ),
    ],
  ),

  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      const Row(
        children: [

          Icon(
            Icons.edit_square,
            color: Color(0xFFFF4D8D),
          ),

          SizedBox(width: 10),

          Text(
            "Buat Postingan",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

        ],
      ),

      SizedBox(height: 20),

TextField(
  controller: postinganController,
  maxLines: 4,

        decoration: InputDecoration(
          hintText: "Apa yang sedang kamu pikirkan?",

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

SizedBox(height: 20),

if (selectedImage != null)
  Column(
    children: [

      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          selectedImage!,
          height: 180,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),

      const SizedBox(height: 15),

    ],
  ),

Row(
  children: [

          ElevatedButton.icon(

            onPressed: pilihFoto,

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade200,
              foregroundColor: Colors.black,
            ),

            icon: const Icon(Icons.photo),

            label: const Text("Pilih Foto"),

          ),

          const Spacer(),

ElevatedButton(

  onPressed: buatPostingan,

  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFFFF4D8D),
  ),

  child: const Text(
    "Posting",
    style: TextStyle(
      color: Colors.white,
    ),
  ),

),

        ],

      ),

    ],
  ),
),

Text("Jumlah postingan: ${postingan.length}"),
const SizedBox(height: 30),
const Text(
  "Postingan Terbaru",
  style: TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 20),
...postingan.map((post) {
  return PostCard(
    post: post,
    user: user,

    onLike: () {
      likePostingan(
        int.parse(post["id"].toString()),
      );
    },

    onDelete: () {
      hapusPostingan(
        int.parse(post["id"].toString()),
      );
    },
  );
}).toList(),

  ],
  ),
  ), 
  ),
  );
  }

  Widget _menu(IconData icon, String title) {
    return Container(
      height: 90,

      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Icon(
            icon,
            color: const Color(0xFFFF4D8D),
            size: 35,
          ),

          const SizedBox(height: 8),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

        ],
      ),
    );
  }
}