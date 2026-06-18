import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';
import 'service_detail_screen.dart';

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {

  List services = [];
  List categories = [];
  bool categoriesLoading = true;

  final search = TextEditingController();
  String category_id = "";

  @override
  void initState() {
    super.initState();
    loadServices();
    loadCategories();
  }

  void loadServices() async {
    final res = await ApiService.getServices();
    setState(() {
      services = res['data'] ?? [];
    });
  }

  Future<void> loadCategories() async {
    final res = await ApiService.getServiceCategories();

    final loadedCategories = res['data'] ?? [];

    setState(() {
      categories = loadedCategories;
      categoriesLoading = false;
    });

    if (!mounted) return;
    for (var c in categories) {
      final image = getCategoryImage(c['category_name']);
      precacheImage(AssetImage(image), context);
    }
  }

  void searchServices() async {
    final res = await ApiService.searchServices(
      search: search.text,
      category_id: category_id,
    );

    setState(() {
      services = res['data'] ?? [];
    });
  }

  void filterByCategory(String id) async {
    setState(() {
      category_id = id;
    });

    final res = await ApiService.searchServices(
      search: search.text,
      category_id: category_id,
    );

    setState(() {
      services = res['data'] ?? [];
    });
  }

  String getCategoryImage(String name) {
    final lower = name.toLowerCase();

    if (lower.contains("hotel") || lower.contains("rent")) {
      return "assets/airbnb.png";
    } else if (lower.contains("restaurant")) {
      return "assets/restaurant.jpg";
    } else if (lower.contains("shop")) {
      return "assets/retail.jpg";
    }

    return "assets/restaurant.jpg";
  }

  @override
  Widget build(BuildContext context) {

    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
                child: Column(
                  children: [

                    // ================= SEARCH =================
                    TextField(
                      controller: search,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        hintText: "Search services...",
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ================= SEARCH BUTTON (WHITE TEXT FIX) =================
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: searchServices,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Search",
                          style: TextStyle(
                            color: Colors.white, // ✔ FIXED: white text
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ================= CATEGORY =================
                    SizedBox(
                      height: 88,
                      child: categoriesLoading
                          ? ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: 3,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                return Container(
                                  width: 110,
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                );
                              },
                            )
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length + 1,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  final isSelected = category_id == "";

                                  return GestureDetector(
                                    onTap: () => filterByCategory(""),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 250),
                                      width: 110,
                                      margin: const EdgeInsets.only(right: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: isSelected
                                            ? Colors.blueGrey.shade200
                                            : Colors.white.withOpacity(0.85),
                                        border: Border.all(color: Colors.black12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "All",
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.black87
                                                : Colors.black54,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                final c = categories[index - 1];
                                final id = c['category_id'].toString();
                                final name = c['category_name'];
                                final image = getCategoryImage(name);
                                final isSelected = category_id == id;

                                return GestureDetector(
                                  onTap: () => filterByCategory(id),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: 140,
                                    margin: const EdgeInsets.only(right: 10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      image: DecorationImage(
                                        image: AssetImage(image),
                                        fit: BoxFit.cover,
                                        colorFilter: ColorFilter.mode(
                                          Colors.black.withOpacity(
                                              isSelected ? 0.25 : 0.45),
                                          BlendMode.darken,
                                        ),
                                      ),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        name,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 6,
                                              color: Colors.black,
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 12),

                    // ================= LIST =================
                    Expanded(
                      child: ListView.builder(
                        itemCount: services.length,
                        itemBuilder: (context, index) {

                          final s = services[index];

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ServiceDetailScreen(
                                    service_id: s['service_id'].toString(),
                                  ),
                                ),
                              );
                            },

                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: const Color(0xFFF8F9FB),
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

                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Container(
                                      height: 180,
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: s['service_image'] != null
                                            ? Image.network(
                                                "http://10.167.163.168/nihongo_api/${s['service_image']}",
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                color: Colors.grey[200],
                                                child: const Icon(Icons.image_not_supported),
                                              ),
                                      ),
                                    ),
                                  ),

                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [

                                        Text(
                                          s['service_name'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          s['category_name'] ?? '',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Row(
                                          children: [
                                            const Icon(Icons.location_on, size: 14),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                s['service_address'] ?? '',
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 10),

                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: s['service_status'] == "approved"
                                                ? Colors.green.shade50
                                                : Colors.orange.shade50,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            s['service_status'] ?? '',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: s['service_status'] == "approved"
                                                  ? Colors.green
                                                  : Colors.orange,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),

                                      ],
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

              // ================= BACK BUTTON =================
              Positioned(
                top: 10,
                left: 10,
                child: GestureDetector(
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
              ),

            ],
          ),
        ),
      ),
    );
  }
}