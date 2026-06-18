import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ApproveFacilitiesScreen extends StatefulWidget {
  const ApproveFacilitiesScreen({super.key});

  @override
  State<ApproveFacilitiesScreen> createState() =>
      _ApproveFacilitiesScreenState();
}

class _ApproveFacilitiesScreenState extends State<ApproveFacilitiesScreen> {

  List facilities = [];
  List filtered = [];

  String selected_category = "all";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final res = await ApiService.getApprovedServices();

    facilities = res['data'] ?? [];
    applyFilter();

    setState(() => loading = false);
  }

  void applyFilter() {
    if (selected_category == "all") {
      filtered = facilities;
    } else {
      filtered = facilities.where((f) {
        return f['category_name'] == selected_category;
      }).toList();
    }
  }

  void changeFilter(String cat) {
    setState(() {
      selected_category = cat;
      applyFilter();
    });
  }

  List<String> getCategories() {
    return facilities
        .map((e) => e['category_name'].toString())
        .toSet()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text("Approved Facilities"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())

          : Column(
              children: [

                // ================= FILTER =================
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [

                      const SizedBox(width: 10),

                      _chip("all"),

                      ...getCategories().map((c) => _chip(c)),

                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ================= LIST =================
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(child: Text("No facilities"))
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {

                            final f = filtered[i];

                            return Container(
                              margin: const EdgeInsets.all(10),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  if (f['service_image'] != null)
                                    Image.network(
                                      "http://10.167.163.168/nihongo_api/${f['service_image']}",
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),

                                  const SizedBox(height: 8),

                                  Text(
                                    f['service_name'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Text(f['category_name'] ?? ''),
                                  Text(f['service_address'] ?? ''),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _chip(String label) {
    final selected = selected_category == label;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => changeFilter(label),
      ),
    );
  }
}