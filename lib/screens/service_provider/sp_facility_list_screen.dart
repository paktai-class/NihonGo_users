import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'sp_service_detail_screen.dart';

class SpFacilityListScreen extends StatefulWidget {
  final String user_id;

  const SpFacilityListScreen({super.key, required this.user_id});

  @override
  State<SpFacilityListScreen> createState() =>
      _SpFacilityListScreenState();
}

class _SpFacilityListScreenState extends State<SpFacilityListScreen> {

  List services = [];
  List filtered = [];
  List categories = [];

  String? category_id;
  bool is_loading = true;
  final List<Color> _lightColors = [
    const Color(0xFFEEF7FF), // soft blue
    const Color(0xFFF7FBEE), // soft green
    const Color(0xFFFFF5EA), // soft orange
    const Color(0xFFF3EEFF), // soft purple
    const Color(0xFFFFF0F6), // soft pink
    const Color(0xFFEFFCF6), // soft teal
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final res = await ApiService.getMyServices(widget.user_id);
    final cat = await ApiService.getServiceCategories();

    services = (res['data'] ?? [])
        .where((s) => s['service_status'] == "approved")
        .toList();

    categories = cat['data'] ?? [];

    filtered = services;

    setState(() {
      is_loading = false;
    });
  }

  void applyFilter(String? id) {
    setState(() {
      category_id = id;

      if (id == null) {
        filtered = services;
      } else {
        filtered = services
            .where((s) => s['category_id'].toString() == id)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    if (is_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [

          // ================= FILTER DROPDOWN =================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300, width: 1),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
            ),
            child: DropdownButton<String>(
              value: category_id,
              hint: const Text("Filter category"),
              isExpanded: true,
              underline: const SizedBox(),
              items: [
                const DropdownMenuItem(value: null, child: Text("All")),
                ...categories.map((c) {
                  return DropdownMenuItem(
                    value: c['category_id'].toString(),
                    child: Text(c['category_name']),
                  );
                })
              ],
              onChanged: applyFilter,
            ),
          ),

          const SizedBox(height: 12),

          // ================= LIST =================
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text("no_data"))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final s = filtered[index];

                      final bg = _lightColors[index % _lightColors.length];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 8,
                              color: Colors.black12,
                              offset: const Offset(0, 4),
                            )
                          ],
                          border: Border.all(color: Colors.white.withOpacity(0.6)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),

                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: bg.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.store, color: Colors.black54),
                          ),

                          title: Text(
                            s['service_name'] ?? "",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),

                          subtitle: Text(
                            s['category_name'] ?? "",
                            style: const TextStyle(color: Colors.black54),
                          ),

                          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),

                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SpServiceDetailScreen(
                                  service_id: s['service_id'].toString(),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}