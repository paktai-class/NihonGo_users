import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../screens/profile_screen.dart';
import '../screens/contact_us_screen.dart';

class AppDrawer extends StatelessWidget {
  final String user_role;

  const AppDrawer({super.key, required this.user_role});

  @override
  Widget build(BuildContext context) {
    final user = SessionService.currentUser;
    final userName = user?['user_name'] ?? "Guest";

    String roleText() {
      if (user_role == "tg") return "TOUR GUIDE";
      if (user_role == "service_provider") return "SERVICE PROVIDER";
      return user_role.toUpperCase();
    }

    final profileImagePath = user?['profile_image']?.toString();
    final profileImageUrl = profileImagePath != null && profileImagePath.isNotEmpty
        ? ApiService.resolveImageUrl(profileImagePath)
        : null;

    return Drawer(
      child: Container(
        color: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ================= PROFILE =================
              Column(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.black12,
                    backgroundImage: profileImageUrl != null && profileImageUrl.isNotEmpty
                        ? NetworkImage(profileImageUrl)
                        : null,
                    child: profileImageUrl == null || profileImageUrl.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 60,
                            color: Colors.black,
                          )
                        : null,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    roleText(),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // ================= MENU ITEMS =================
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _menuBox(
                      icon: Icons.person,
                      title: "Profile",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _menuBox(
                      icon: Icons.contact_mail,
                      title: "Contact Us",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ContactUsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // ================= LOGOUT =================
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    SessionService.logout(context);
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= MENU BOX DESIGN =================
  Widget _menuBox({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.12),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.black),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14),
          ],
        ),
      ),
    );
  }
}