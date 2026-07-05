import 'dart:convert';
import 'dart:io';
import '../config/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../services/session.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {

  Map user = {};

  List postingan = [];

  bool loading = true;

  final namaController = TextEditingController();
  final umurController = TextEditingController();
  final kotaController = TextEditingController();
  final genderController = TextEditingController();
  final emailController = TextEditingController();
  final hpController = TextEditingController();
  final bioController = TextEditingController();

  File? fotoBaru;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    getProfil();
  }

  Future<void> getProfil() async {

final response = await http.get(
  Uri.parse(
    "${Api.baseUrl}/api/profil/${Session.user["id"]}",
  ),
);

print("==================================");
print(response.body);
print("==================================");

final data = jsonDecode(response.body);

user = data["user"];

Session.user = data["user"];

print("FOTO PROFIL : ${user["foto"]}");

postingan = data["postingan"];

    namaController.text = user["nama"] ?? "";
    umurController.text = user["umur"].toString();
    kotaController.text = user["kota"] ?? "";
    genderController.text = user["gender"] ?? "";
    emailController.text = user["email"] ?? "";
    hpController.text = user["nomor_hp"] ?? "";
    bioController.text = user["bio"] ?? "";

    setState(() {
      loading = false;
    });

  }

  Future<void> pilihFoto() async {

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if(image != null){

      setState(() {
        fotoBaru = File(image.path);
      });

    }

  }

Future<void> simpanProfil() async {

  var request = http.MultipartRequest(
    "POST",
    Uri.parse("${Api.baseUrl}/api/update-profil"),
  );

  request.fields["user_id"] = Session.user["id"].toString();
  request.fields["nama"] = namaController.text;
  request.fields["umur"] = umurController.text;
  request.fields["kota"] = kotaController.text;
  request.fields["gender"] = genderController.text;
  request.fields["nomor_hp"] = hpController.text;
  request.fields["bio"] = bioController.text;

  if (fotoBaru != null) {
    request.files.add(
      await http.MultipartFile.fromPath(
        "foto",
        fotoBaru!.path,
      ),
    );
  }

  var response = await request.send();

  var hasil = await response.stream.bytesToString();

  var data = jsonDecode(hasil);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(data["message"]),
    ),
  );

  if (data["success"] == true) {

    fotoBaru = null;

    await getProfil();

    setState(() {});

  }

}

  @override
  Widget build(BuildContext context) {

    if(loading){
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      appBar: AppBar(
        backgroundColor: const Color(0xFFFF4D8D),
        foregroundColor: Colors.white,
        title: const Text("Profil"),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            GestureDetector(

              onTap: pilihFoto,

              child: CircleAvatar(

                radius: 60,

backgroundImage: fotoBaru != null
    ? FileImage(fotoBaru!)
    : NetworkImage(
        "${Api.baseUrl}/uploads_profil/${user["foto"]}?v=${DateTime.now().millisecondsSinceEpoch}",
      ) as ImageProvider,

              ),

            ),

            const SizedBox(height: 15),

            const Text(
              "Ketuk foto untuk mengganti",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: "Nama",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: umurController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Umur",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: kotaController,
              decoration: const InputDecoration(
                labelText: "Kota",
              ),
            ),

            const SizedBox(height: 15),

DropdownButtonFormField<String>(
value: genderController.text.trim().isEmpty
    ? null
    : genderController.text.trim().toLowerCase(),
  decoration: InputDecoration(
    labelText: "Jenis Kelamin",
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 15,
      vertical: 16,
    ),
  ),
items: const [
  DropdownMenuItem(
    value: "laki-laki",
    child: Text("Laki-laki"),
  ),
  DropdownMenuItem(
    value: "perempuan",
    child: Text("Perempuan"),
  ),
],
  onChanged: (value) {
    if (value != null) {
      genderController.text = value;
    }
  },
),

            const SizedBox(height: 15),

            TextField(
              controller: emailController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Email",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: hpController,
              decoration: const InputDecoration(
                labelText: "Nomor HP",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: bioController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Bio",
              ),
            ),

            const SizedBox(height: 25),
ElevatedButton.icon(
  onPressed: simpanProfil,
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFFFF4D8D),
    minimumSize: const Size(double.infinity, 55),
  ),
  icon: const Icon(
    Icons.save,
    color: Colors.white,
  ),
  label: const Text(
    "Simpan Perubahan",
    style: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
  ),
),

const SizedBox(height: 35),

const Align(
  alignment: Alignment.centerLeft,
  child: Text(
    "Postingan Saya",
    style: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
    ),
  ),
),

const SizedBox(height: 15),

...postingan.map((post) {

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

          Text(
            post["isi"],
            style: const TextStyle(
              fontSize: 16,
            ),
          ),

          if (post["foto"] != null &&
              post["foto"].toString().isNotEmpty) ...[

            const SizedBox(height: 12),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                "${Api.baseUrl}/uploads_postingan/${post["foto"]}",
                fit: BoxFit.cover,
              ),
            ),

          ],

          const SizedBox(height: 10),

          Text(
            post["tanggal"],
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),

        ],

      ),

    ),

  );

}).toList(),

const SizedBox(height: 30),

          ],

        ),

      ),

    );

  }

}