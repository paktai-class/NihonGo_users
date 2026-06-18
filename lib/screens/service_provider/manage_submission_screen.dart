import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_service_screen.dart';
import 'sp_main_screen.dart';

class ManageSubmissionScreen extends StatefulWidget {
  final String user_id;

  const ManageSubmissionScreen({super.key, required this.user_id});

  @override
  State<ManageSubmissionScreen> createState() =>
      _ManageSubmissionScreenState();
}

class _ManageSubmissionScreenState
    extends State<ManageSubmissionScreen> {

  List submissions = [];
  List filtered_submissions = [];

  String selected_filter = "pending";
  bool is_loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<bool> onBackPressed() async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const ServiceProviderMainScreen(),
      ),
      (route) => false,
    );
    return false;
  }

  void loadData() async {
    final res = await ApiService.getMyServices(widget.user_id);

    submissions = res['data'] ?? [];
    applyFilter();

    setState(() {
      is_loading = false;
    });
  }

  void applyFilter() {
    filtered_submissions = submissions.where((s) {
      return s['service_status'] == selected_filter;
    }).toList();
  }

  void changeFilter(String status) {
    setState(() {
      selected_filter = status;
      applyFilter();
    });
  }

  Color getColor(String status) {
    if (status == "approved") return Colors.green;
    if (status == "rejected") return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onBackPressed,
      child: Scaffold(
        backgroundColor: Colors.transparent,

        appBar: AppBar(
          title: const Text("My Services"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),

        body: is_loading
            ? const Center(child: CircularProgressIndicator())

            : Column(
                children: [

                  // ================= FILTER TABS =================
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        _filterButton("pending", Colors.orange),
                        _filterButton("approved", Colors.green),
                        _filterButton("rejected", Colors.red),
                      ],
                    ),
                  ),

                  // ================= LIST =================
                  Expanded(
                    child: filtered_submissions.isEmpty
                        ? const Center(
                            child: Text(
                              "No submissions found",
                              style: TextStyle(color: Colors.grey),
                            ),
                          )

                        : ListView.builder(
                            itemCount: filtered_submissions.length,
                            itemBuilder: (context, index) {
                              final s = filtered_submissions[index];

                              return Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),

                                padding: const EdgeInsets.all(14),

                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 10,
                                      color: Colors.black12,
                                    )
                                  ],
                                ),

                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [

                                    // ================= TITLE =================
                                    Text(
                                      s['service_name'] ?? "",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Text(
                                      s['category_name'] ?? "",
                                      style: const TextStyle(
                                        color: Colors.black54,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    // ================= STATUS BADGE =================
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: getColor(
                                                s['service_status'])
                                            .withOpacity(0.15),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        (s['service_status'] ?? "")
                                            .toUpperCase(),
                                        style: TextStyle(
                                          color: getColor(
                                              s['service_status']),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    // ================= ACTIONS =================
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.end,
                                      children: [

                                        IconButton(
                                          icon: const Icon(Icons.edit),
                                          onPressed: s['service_status'] ==
                                                  "approved"
                                              ? () async {
                                                  final result =
                                                      await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          EditServiceScreen(
                                                        service: s,
                                                        user_id:
                                                            widget.user_id,
                                                      ),
                                                    ),
                                                  );

                                                  if (result == true) {
                                                    loadData();
                                                  }
                                                }
                                              : null,
                                        ),

                                        IconButton(
                                          icon: const Icon(Icons.delete),
                                          onPressed: () async {
                                            final res = await ApiService
                                                .deleteService(
                                              service_id:
                                                  s['service_id']
                                                      .toString(),
                                              user_id: widget.user_id,
                                            );

                                            ScaffoldMessenger.of(
                                                    context)
                                                .showSnackBar(SnackBar(
                                                    content: Text(
                                                        res['message'])));

                                            loadData();
                                          },
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  // ================= FILTER BUTTON UI =================
  Widget _filterButton(String status, Color color) {
    final isActive = selected_filter == status;

    return Expanded(
      child: GestureDetector(
        onTap: () => changeFilter(status),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),

          decoration: BoxDecoration(
            color: isActive ? color : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),

          child: Center(
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                color: isActive ? Colors.white : color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}