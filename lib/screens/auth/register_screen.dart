import 'package:flutter/material.dart';
import '../../services/api_service.dart';

import '../../widgets/global_background_wrapper.dart';

class RegisterScreen extends StatefulWidget {
  final String user_role;

  const RegisterScreen({super.key, required this.user_role});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final user_name = TextEditingController();
  final user_email = TextEditingController();
  final user_password = TextEditingController();
  final user_phone = TextEditingController();

  void register() async {

    // ================= VALIDATION ADDED =================
    if (user_name.text.isEmpty ||
        user_email.text.isEmpty ||
        user_phone.text.isEmpty ||
        user_password.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("please fill all information"),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    final res = await ApiService.register({
      "user_name": user_name.text,
      "user_email": user_email.text,
      "user_password": user_password.text,
      "user_phone": user_phone.text,
      "user_role": widget.user_role,
    });

    if (res['status'] == 'success') {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("register_success"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  InputDecoration _input(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white.withOpacity(0.85),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  String getTitle() {
    if (widget.user_role == 'tour_guide') {
      return "Tour Guide Register";
    } else {
      return "Service Provider Register";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlobalBackgroundWrapper(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // ================= LOGO =================
                Image.asset(
                  'assets/logo.png',
                  width: 250,
                  height: 250,
                ),

                const SizedBox(height: 10),

                // ================= TITLE =================
                Text(
                  getTitle(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 30),

                // ================= REGISTER CARD =================
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 20,
                        color: Colors.black26,
                      )
                    ],
                  ),
                  child: Column(
                    children: [

                      TextField(
                        controller: user_name,
                        decoration: _input("Name"),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: user_email,
                        decoration: _input("Email"),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: user_phone,
                        decoration: _input("Phone"),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: user_password,
                        obscureText: true,
                        decoration: _input("Password"),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: register,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text("REGISTER"),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // ================= BACK TO LOGIN ADDED =================
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Back to Login",
                          style: TextStyle(color: Color.fromARGB(255, 5, 0, 0)),
                        ),
                      ),

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}