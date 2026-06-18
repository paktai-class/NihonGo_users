import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../tour_guide/tg_main_screen.dart';
import '../service_provider/sp_main_screen.dart';
import '../../services/session_service.dart';
import 'register_screen.dart';

import '../../widgets/global_background_wrapper.dart';

class LoginScreen extends StatefulWidget {
  final String user_role;

  const LoginScreen({super.key, required this.user_role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final user_email = TextEditingController();
  final user_password = TextEditingController();

  bool is_loading = false;

  // ================= INPUT DECORATION =================
  InputDecoration _input(String label, bool isError) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white.withOpacity(0.85),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isError ? Colors.red : Colors.transparent,
          width: 2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isError ? Colors.red : Colors.blue,
          width: 2,
        ),
      ),
    );
  }

  // ================= LOGIN FUNCTION =================
  void login() async {

    FocusScope.of(context).unfocus();

    if (user_email.text.isEmpty || user_password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("please enter email and password"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      is_loading = true;
    });

    final res = await ApiService.login(
      user_email: user_email.text,
      user_password: user_password.text,
    );

    setState(() {
      is_loading = false;
    });

    if (res['status'] == 'success') {
      final user = res['user'];
      SessionService.setUser(user);

      if (user['user_role'] == 'tour_guide') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TourGuideMainScreen(
              user_id: user['user_id'].toString(),
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const ServiceProviderMainScreen(),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'])),
      );
    }
  }

  // ================= TITLE =================
  String getTitle() {
    if (widget.user_role == 'tour_guide') {
      return "Tour Guide Login";
    } else {
      return "Service Provider Login";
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

                // ================= LOGIN CARD =================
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
                        controller: user_email,
                        decoration: _input(
                          "Email",
                          user_email.text.isEmpty,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: user_password,
                        obscureText: true,
                        decoration: _input(
                          "Password",
                          user_password.text.isEmpty,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: is_loading ? null : login,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: is_loading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text("LOGIN"),
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RegisterScreen(
                                user_role: widget.user_role,
                              ),
                            ),
                          );
                        },
                        child: const Text("Create new account"),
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