import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';

class AddServiceScreen extends StatefulWidget {
  final String user_id;

  const AddServiceScreen({super.key, required this.user_id});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  List categories = [];
  String? selectedCategory;

  final service_name_controller = TextEditingController();
  final service_description_controller = TextEditingController();
  final service_address_controller = TextEditingController();

  final company_name_controller = TextEditingController();
  final registration_number_controller = TextEditingController();
  final price_range_controller = TextEditingController();
  final availability_controller = TextEditingController();
  final latitude_controller = TextEditingController();
  final longitude_controller = TextEditingController();
  final phone_controller = TextEditingController();
  final email_controller = TextEditingController();
  final whatsapp_controller = TextEditingController();
  final certification_body_controller = TextEditingController();
  final certificate_valid_until_controller = TextEditingController();
  final declared_by_controller = TextEditingController();

  String? certificatePath;
  String? imagePath;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  void loadCategories() async {
    final res = await ApiService.getServiceCategories();
    setState(() {
      categories = res['data'] ?? [];
    });
  }

  void pickCertificate() async {
    var result = await FilePicker.pickFiles();
    if (result != null) {
      setState(() {
        certificatePath = result.files.single.path;
      });
    }
  }

  void pickImage() async {
    var result = await FilePicker.pickFiles(type: FileType.image);
    if (result != null) {
      setState(() {
        imagePath = result.files.single.path;
      });
    }
  }

  void submit() async {
    if (selectedCategory == null) return;

    final res = await ApiService.submitService(
      user_id: widget.user_id,
      category_id: selectedCategory!,
      service_name: service_name_controller.text,
      service_description: service_description_controller.text,
      service_address: service_address_controller.text,
      company_name: company_name_controller.text,
      registration_number: registration_number_controller.text,
      price_range: price_range_controller.text,
      availability: availability_controller.text,
      latitude: latitude_controller.text,
      longitude: longitude_controller.text,
      phone: phone_controller.text,
      email: email_controller.text,
      whatsapp: whatsapp_controller.text,
      certification_body: certification_body_controller.text,
      certificate_valid_until: certificate_valid_until_controller.text,
      declared_by: declared_by_controller.text,
      image_path: imagePath,
      file_path: certificatePath,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'] ?? "Submitted")),
    );

    Navigator.pop(context);
  }

  // ================= INPUT =================
  Widget input(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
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

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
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
          title: const Text("Add Service"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.98),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    color: Colors.black.withOpacity(0.06),
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  sectionTitle("Basic Info"),
                  input(service_name_controller, "Service Name"),
                  input(service_description_controller, "Description"),
                  input(service_address_controller, "Address"),

                  const SizedBox(height: 8),
                  sectionTitle("Company Info"),
                  input(company_name_controller, "Company Name"),
                  input(registration_number_controller, "Registration Number"),
                  input(price_range_controller, "Price Range"),
                  input(availability_controller, "Availability"),

                  const SizedBox(height: 8),
                  sectionTitle("Location"),
                  input(latitude_controller, "Latitude"),
                  input(longitude_controller, "Longitude"),

                  const SizedBox(height: 8),
                  sectionTitle("Contact"),
                  input(phone_controller, "Phone"),
                  input(email_controller, "Email"),
                  input(whatsapp_controller, "WhatsApp"),

                  const SizedBox(height: 8),
                  sectionTitle("Certification"),
                  input(certification_body_controller, "Certification Body"),
                  input(certificate_valid_until_controller, "Valid Until"),
                  input(declared_by_controller, "Declared By"),

                  const SizedBox(height: 8),
                  sectionTitle("Category"),

                  // ================= FIXED DROPDOWN =================
                  SizedBox(
                    width: double.infinity,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selectedCategory,
                      items: categories.map<DropdownMenuItem<String>>((c) {
                        return DropdownMenuItem(
                          value: c['category_id'].toString(),
                          child: Text(
                            c['category_name'].toString(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() {
                        selectedCategory = v.toString();
                      }),
                      decoration: InputDecoration(
                        labelText: "Category",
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
                  ),

                  const SizedBox(height: 20),
                  sectionTitle("Media"),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: pickImage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade50,
                            foregroundColor: Colors.blue.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.blue.shade200, width: 1),
                            ),
                          ),
                          icon: const Icon(Icons.image, size: 18),
                          label: Text(
                            imagePath == null ? "Upload Image" : "Image ✓",
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: pickCertificate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade50,
                            foregroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.green.shade200, width: 1),
                            ),
                          ),
                          icon: const Icon(Icons.file_present, size: 18),
                          label: Text(
                            certificatePath == null ? "Upload Cert" : "Cert ✓",
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.blue.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "SUBMIT SERVICE",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}