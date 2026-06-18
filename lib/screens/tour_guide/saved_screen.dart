import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';
import 'service_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  final String user_id;

  const SavedScreen({super.key, required this.user_id});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {

  List data = [];
  bool is_loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final res = await ApiService.getUserFavourites(widget.user_id);

    setState(() {
      data = res['data'] ?? [];
      is_loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (is_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              // ================= CONTENT =================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 70, 16, 16),
                child: Column(
                  children: [

                    Expanded(
                      child: data.isEmpty
                          ? const Center(
                              child: Text(
                                "No saved services",
                                style: TextStyle(color: Colors.black54),
                              ),
                            )
                          : ListView.builder(
                              itemCount: data.length,
                              itemBuilder: (context, index) {

                                final item = data[index];

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ServiceDetailScreen(
                                          service_id: item['service_id'].toString(),
                                        ),
                                      ),
                                    );
                                  },

                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 14),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8F9FB),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 8,
                                          offset: Offset(0, 3),
                                        )
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [

                                        Text(
                                          item['service_name'] ?? "-",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          item['service_address'] ?? "-",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 13,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: item['service_status'] == "approved"
                                                ? Colors.green.shade50
                                                : Colors.orange.shade50,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            item['service_status'] ?? "-",
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: item['service_status'] == "approved"
                                                  ? Colors.green
                                                  : Colors.orange,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),

                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),

              // ================= HEADER (NO BACKGROUND COLOR) =================
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Row(
                  children: [

                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),

                    const SizedBox(width: 12),

                    const Text(
                      "Saved Services",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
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