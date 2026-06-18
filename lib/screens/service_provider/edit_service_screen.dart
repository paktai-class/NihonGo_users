import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';

class EditServiceScreen extends StatefulWidget {
  final Map service;
  final String user_id;

  const EditServiceScreen({
    super.key,
    required this.service,
    required this.user_id,
  });

  @override
  State<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<EditServiceScreen> {
  late TextEditingController service_name;
  late TextEditingController service_description;
  late TextEditingController service_address;

  List categories = [];
  String? category_id;

  File? service_image;
  String? existing_image;

  bool is_loading = true;

  // 🔥 FIX: BASE URL (EMULATOR SAFE)
  final String baseUrl = "http://10.167.163.168/nihongo_api/";

  @override
  void initState() {
    super.initState();

    service_name = TextEditingController(
      text: widget.service['service_name'],
    );

    service_description = TextEditingController(
      text: widget.service['service_description'],
    );

    service_address = TextEditingController(
      text: widget.service['service_address'],
    );

    category_id = widget.service['category_id'].toString();

    loadCategories();

    // 🔥 FIX IMAGE URL PROPERLY
    String img = widget.service['service_image'] ?? "";

    if (img.isNotEmpty && !img.startsWith("http")) {
      existing_image = baseUrl + img;
    } else {
      existing_image = img;
    }
  }

  void loadCategories() async {
    final res = await ApiService.getServiceCategories();

    setState(() {
      categories = res['data'] ?? [];
      is_loading = false;

      bool exists = categories.any(
        (c) => c['category_id'].toString() == category_id,
      );

      if (!exists && categories.isNotEmpty) {
        category_id = categories.first['category_id'].toString();
      }
    });
  }

  void pickServiceImage() async {
    FilePickerResult? result =
        await FilePicker.pickFiles(type: FileType.image);

    if (result != null && result.files.single.path != null) {
      setState(() {
        service_image = File(result.files.single.path!);
      });
    }
  }

  void update() async {
    final res = await ApiService.updateService(
      service_id: widget.service['service_id'].toString(),
      user_id: widget.user_id,
      category_id: category_id ?? "",
      service_name: service_name.text,
      service_description: service_description.text,
      service_address: service_address.text,
    );

    if (service_image != null) {
      await ApiService.updateServiceImage(
        service_id: widget.service['service_id'].toString(),
        image_path: service_image!.path,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'] ?? 'updated')),
    );

    Navigator.pop(context, true);
  }

  Widget buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.blue, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        appBar: AppBar(
          title: const Text("Edit Service"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),

        body: is_loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ================= IMAGE SECTION =================
                    Container(
                      height: 220,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: service_image != null
                          ? Image.file(
                              service_image!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                          : (existing_image != null &&
                                  existing_image!.isNotEmpty)
                              ? Image.network(
                                  existing_image!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (a, b, c) => const Center(
                                    child: Icon(Icons.broken_image, size: 60, color: Colors.grey),
                                  ),
                                )
                              : const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                ),
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: pickServiceImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade50,
                        foregroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.blue.shade200, width: 1),
                        ),
                      ),
                      icon: const Icon(Icons.photo_camera, size: 18),
                      label: Text(
                        service_image != null ? "Image Changed ✓" : "Change Image",
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ================= FORM SECTION =================
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.98),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Service Details",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 14),

                          buildField("Service Name", service_name),
                          buildField("Service Description", service_description),
                          buildField("Service Address", service_address),

                          const SizedBox(height: 8),
                          const Text(
                            "Category",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),

                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: category_id,
                            items: categories.map<DropdownMenuItem<String>>((c) {
                              return DropdownMenuItem<String>(
                                value: c['category_id'].toString(),
                                child: Text(c['category_name']),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                category_id = value;
                              });
                            },
                            decoration: InputDecoration(
                              labelText: "Select Category",
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Colors.blue, width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),

                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: Colors.green.shade600,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: update,
                              child: const Text(
                                "UPDATE SERVICE",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}