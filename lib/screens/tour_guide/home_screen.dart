import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/session_service.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';
import 'saved_screen.dart';
import 'service_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final String user_id;

  const HomeScreen({super.key, required this.user_id});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  Timer? _timer;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List service_feed = [];
  String statusSearch = "";
  String statusFilter = "all";
  bool isStatusExpanded = false;
  final TextEditingController statusSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();

    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
    });

    loadServiceFeed();
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    statusSearchController.dispose();
    super.dispose();
  }

  // ================= FIX: REMOVE APPROVED =================
  void loadServiceFeed() async {

    final res = await ApiService.getServiceStatusFeed();

    final raw = res['data'] ?? [];

    setState(() {

      service_feed = List<Map<String, dynamic>>.from(raw)
          .where((item) {

            final status =
                (item['status'] ?? item['service_status'] ?? '')
                    .toString()
                    .toLowerCase();

            return status == "pending" || status == "rejected";

          })
          .toList();
    });
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 18) return "Good Afternoon";
    return "Good Evening";
  }

  IconData getGreetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 12) return Icons.wb_sunny;
    if (hour < 18) return Icons.wb_sunny_outlined;
    return Icons.nightlight_round;
  }

  Widget quickAction(IconData icon, String label) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 28,
            color: icon == Icons.favorite ? Colors.red : null,
          ),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12))
        ],
      ),
    );
  }

  // ================= FIXED COLORS =================
  Color getStatusColor(String status) {

    status = status.toLowerCase();

    switch (status) {

      case "approved":
        return Colors.green;

      case "rejected":
        return Colors.red;

      case "pending":
        return Colors.amber;

      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> get filteredServiceFeed {
    return List<Map<String, dynamic>>.from(service_feed).where((item) {
      final status =
          (item['status'] ?? item['service_status'] ?? '')
              .toString()
              .toLowerCase();

      if (statusFilter != "all" && status != statusFilter) {
        return false;
      }

      if (statusSearch.isEmpty) return true;

      final title = (item['service_name'] ?? '').toString().toLowerCase();
      final search = statusSearch.toLowerCase();
      return title.contains(search) || status.contains(search);
    }).toList();
  }

  void toggleStatusExpanded() {
    setState(() {
      isStatusExpanded = !isStatusExpanded;
    });
  }

  Widget statusFilterChip(String label, String value) {
    final isSelected = statusFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          statusFilter = value;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.black12,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final userName =
        SessionService.currentUser?['user_name'] ?? 'Guest';

    return GlobalBackgroundWrapper(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 70, 16, 16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.92),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(getGreetingIcon(),
                                    size: 40, color: Colors.orange),
                                const SizedBox(width: 15),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(getGreeting(),
                                        style: const TextStyle(fontSize: 14, color: Colors.grey)),
                                    Text(userName,
                                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Today Overview",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text("Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}"),
                            const Text("Status: Ready for exploration"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Quick Actions",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 10),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SavedScreen(user_id: widget.user_id),
                                  ),
                                );
                              },
                              child: quickAction(Icons.favorite, "Saved"),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Service Status Updates",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            onPressed: toggleStatusExpanded,
                            icon: Icon(
                              isStatusExpanded ? Icons.fullscreen_exit : Icons.fullscreen,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: statusSearchController,
                              onChanged: (value) {
                                setState(() => statusSearch = value);
                              },
                              decoration: InputDecoration(
                                hintText: "Search status updates",
                                prefixIcon: const Icon(Icons.search),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  statusFilterChip("All", "all"),
                                  statusFilterChip("Pending", "pending"),
                                  statusFilterChip("Rejected", "rejected"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      Container(
                        height: 250,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: filteredServiceFeed.isEmpty
                            ? const Center(child: Text("No updates"))
                            : ListView.builder(
                                itemCount: filteredServiceFeed.length,
                                itemBuilder: (context, index) {

                                  final s = filteredServiceFeed[index];

                                  final status =
                                      (s['status'] ?? s['service_status'] ?? '')
                                          .toString()
                                          .toLowerCase();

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
                                      margin: const EdgeInsets.only(bottom: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          )
                                        ],
                                      ),
                                      child: Row(
                                        children: [

                                          Container(
                                            width: 6,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: getStatusColor(status),
                                              borderRadius: const BorderRadius.only(
                                                topLeft: Radius.circular(14),
                                                bottomLeft: Radius.circular(14),
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Row(
                                                children: [

                                                  Icon(

                                                    status == "pending"
                                                        ? Icons.schedule
                                                        : status == "rejected"
                                                            ? Icons.cancel
                                                            : Icons.check_circle,

                                                    color: getStatusColor(status),

                                                  ),

                                                  const SizedBox(width: 10),

                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          s['service_name'] ?? '',
                                                          style: const TextStyle(
                                                            fontWeight: FontWeight.bold,
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Text(
                                                          "Status: ${status.toUpperCase()}",
                                                          style: TextStyle(
                                                            color: getStatusColor(status),
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        const Text(
                                                          "Tap to view details",
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  Text(
                                                    status == "pending"
                                                        ? "PLAN"
                                                        : "AVOID",
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      color: getStatusColor(status),
                                                      fontSize: 13,
                                                    ),
                                                  ),

                                                ],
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
              ),

              if (isStatusExpanded)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.45),
                    child: SafeArea(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        "Service Status Updates",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: toggleStatusExpanded,
                                        icon: const Icon(Icons.close),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: statusSearchController,
                                    onChanged: (value) {
                                      setState(() => statusSearch = value);
                                    },
                                    decoration: InputDecoration(
                                      hintText: "Search status updates",
                                      prefixIcon: const Icon(Icons.search),
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        statusFilterChip("All", "all"),
                                        statusFilterChip("Pending", "pending"),
                                        statusFilterChip("Rejected", "rejected"),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: filteredServiceFeed.isEmpty
                                  ? const Center(child: Text("No updates"))
                                  : ListView.builder(
                                      itemCount: filteredServiceFeed.length,
                                      itemBuilder: (context, index) {
                                        final s = filteredServiceFeed[index];
                                        final status =
                                            (s['status'] ?? s['service_status'] ?? '')
                                                .toString()
                                                .toLowerCase();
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
                                            margin: const EdgeInsets.only(bottom: 12),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade50,
                                              borderRadius: BorderRadius.circular(14),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.04),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 3),
                                                )
                                              ],
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 6,
                                                  height: 80,
                                                  decoration: BoxDecoration(
                                                    color: getStatusColor(status),
                                                    borderRadius: const BorderRadius.only(
                                                      topLeft: Radius.circular(14),
                                                      bottomLeft: Radius.circular(14),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(12),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          status == "pending"
                                                              ? Icons.schedule
                                                              : status == "rejected"
                                                                  ? Icons.cancel
                                                                  : Icons.check_circle,
                                                          color: getStatusColor(status),
                                                        ),
                                                        const SizedBox(width: 10),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                s['service_name'] ?? '',
                                                                style: const TextStyle(
                                                                  fontWeight: FontWeight.bold,
                                                                  fontSize: 14,
                                                                ),
                                                              ),
                                                              const SizedBox(height: 4),
                                                              Text(
                                                                "Status: ${status.toUpperCase()}",
                                                                style: TextStyle(
                                                                  color: getStatusColor(status),
                                                                  fontSize: 12,
                                                                  fontWeight: FontWeight.bold,
                                                                ),
                                                              ),
                                                              const SizedBox(height: 4),
                                                              const Text(
                                                                "Tap to view details",
                                                                style: TextStyle(
                                                                  fontSize: 11,
                                                                  color: Colors.grey,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Text(
                                                          status == "pending" ? "PLAN" : "AVOID",
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.bold,
                                                            color: getStatusColor(status),
                                                            fontSize: 13,
                                                          ),
                                                        ),
                                                      ],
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
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              Positioned(
                top: 10,
                left: 10,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _scaffoldKey.currentState?.openDrawer(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.menu, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text("HOME",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        )),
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