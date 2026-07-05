import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'register_screen.dart';
import '../services/session.dart';
import '../config/api.dart';
import 'dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;

  Future<void> login() async {

    setState(() {
      loading = true;
    });

    try {

final response = await http.post(
  Uri.parse("${Api.baseUrl}/api/login"),
  headers: {
    "Accept": "application/json",
  },
  body: {
    "email": emailController.text,
    "password": passwordController.text,
  },
);

print("LOGIN STATUS : ${response.statusCode}");
print("LOGIN BODY : ${response.body}");

final data = jsonDecode(response.body);
print("HASIL LOGIN:");
print(data);
      if (response.statusCode == 200 &&
          data["success"] == true) {

            Session.user = data["user"];

print(Session.user);

Navigator.pushReplacement(

  context,

  MaterialPageRoute(

    builder: (_) => DashboardScreen(
      userLogin: data["user"],
    ),

  ),

);

      } else {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(

            content: Text(data["message"]),

          ),

        );

      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(e.toString()),

        ),

      );

    }

    setState(() {
      loading = false;
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFFF4D8D),

      body: SafeArea(

        child: Padding(

          padding: const EdgeInsets.all(30),

          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              const Icon(
                Icons.favorite,
                size: 90,
                color: Colors.white,
              ),

              const SizedBox(height: 15),

              const Text(
                "Teman Rindu",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 50),

              TextField(

                controller: emailController,

                decoration: InputDecoration(

                  hintText: "Email",

                  prefixIcon: const Icon(Icons.email),

                  filled: true,

                  fillColor: Colors.white,

                  border: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(15),

                    borderSide: BorderSide.none,

                  ),

                ),

              ),

              const SizedBox(height:20),

              TextField(

                controller: passwordController,

                obscureText: true,

                decoration: InputDecoration(

                  hintText: "Password",

                  prefixIcon: const Icon(Icons.lock),

                  filled: true,

                  fillColor: Colors.white,

                  border: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(15),

                    borderSide: BorderSide.none,

                  ),

                ),

              ),

              const SizedBox(height:30),

              SizedBox(

                width: double.infinity,

                height: 55,

                child: ElevatedButton(

                  onPressed: loading ? null : login,

                  style: ElevatedButton.styleFrom(

                    backgroundColor: Colors.white,

                    foregroundColor: Colors.pink,

                    shape: RoundedRectangleBorder(

                      borderRadius: BorderRadius.circular(15),

                    ),

                  ),

                  child: loading

                      ? const CircularProgressIndicator()

                      : const Text(

                          "LOGIN",

                          style: TextStyle(

                            fontWeight: FontWeight.bold,

                            fontSize: 18,

                          ),

                        ),

                ),

              ),

              const SizedBox(height:20),

              TextButton(

                onPressed: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) => const RegisterScreen(),

                    ),

                  );

                },

                child: const Text(

                  "Belum punya akun? Daftar",

                  style: TextStyle(

                    color: Colors.white,

                    fontSize: 16,

                  ),

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }

}