import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../services/session_service.dart';
import '../widgets/global_background_wrapper.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  bool isEditing = false;

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  File? profileImageFile;
  String? profileImagePath;

  @override
  void initState() {
    super.initState();

    final user = SessionService.currentUser;

    nameController = TextEditingController(text: user?['user_name'] ?? '');
    emailController = TextEditingController(text: user?['user_email'] ?? '');
    phoneController = TextEditingController(text: user?['user_phone'] ?? '');

    profileImagePath = _resolveProfileImagePath(user?['profile_image']?.toString());
  }

  String? _resolveProfileImagePath(String? path) {
    if (path == null || path.isEmpty) return null;
    final resolved = ApiService.resolveImageUrl(path);
    return resolved.isEmpty ? null : resolved;
  }

  void pickProfileImage() async {
    FilePickerResult? result =
        await FilePicker.pickFiles(type: FileType.image);

    if (result != null) {
      setState(() {
        profileImageFile = File(result.files.single.path!);
      });
    }
  }

  void saveProfile() async {

    final res = await ApiService.updateProfile({
      "user_id": SessionService.currentUser?['user_id'],
      "user_name": nameController.text,
      "user_email": emailController.text,
      "user_phone": phoneController.text,
      "profile_image": profileImageFile?.path,
    });

    if (res['status'] == 'success') {
      final updatedUser = res['user'] ?? SessionService.currentUser;

      if (updatedUser is Map<String, dynamic>) {
        if (updatedUser['profile_image'] != null) {
          updatedUser['profile_image'] = ApiService.resolveImageUrl(updatedUser['profile_image'].toString());
        }
        SessionService.setUser(updatedUser);
      }

      setState(() {
        isEditing = false;
        profileImageFile = null;
        profileImagePath = _resolveProfileImagePath(SessionService.currentUser?['profile_image']?.toString());
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated")),
      );
    }
  }

  Widget inputBox(String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54)),

          const SizedBox(height: 6),

          TextField(
            controller: controller,
            enabled: isEditing,
            decoration: const InputDecoration(
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        appBar: AppBar(
          title: const Text("Profile"),
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [

                    GestureDetector(
                      onTap: isEditing ? pickProfileImage : null,
                      child: CircleAvatar(
                        radius: 45,
                        backgroundImage: profileImageFile != null
                            ? FileImage(profileImageFile!)
                            : (profileImagePath != null && profileImagePath!.isNotEmpty)
                                ? NetworkImage(profileImagePath!)
                                : null,
                        child: (profileImageFile == null &&
                                (profileImagePath == null || profileImagePath!.isEmpty))
                            ? const Icon(Icons.person, size: 40)
                            : null,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(isEditing ? "Tap to change image" : "Profile"),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              inputBox("Name", nameController),
              inputBox("Email", emailController),
              inputBox("Phone", phoneController),

              const SizedBox(height: 10),

              if (!isEditing)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => setState(() => isEditing = true),
                    child: const Text("Edit Profile"),
                  ),
                ),

              if (isEditing)
                Row(
                  children: [

                    Expanded(
                      child: ElevatedButton(
                        onPressed: saveProfile,
                        child: const Text("Save"),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => isEditing = false),
                        child: const Text("Cancel"),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}