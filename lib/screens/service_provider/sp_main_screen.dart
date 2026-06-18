import 'package:flutter/material.dart';
import '../../services/session_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/global_background_wrapper.dart';
import '../../widgets/notification_bell.dart'; // ✅ ADD THIS

import 'add_service_screen.dart';
import '../../services/api_service.dart';
import 'manage_submission_screen.dart';
import 'sp_facility_list_screen.dart'; // ✅ NEW

class ServiceProviderMainScreen extends StatefulWidget {
  const ServiceProviderMainScreen({super.key});

  @override
  State<ServiceProviderMainScreen> createState() =>
      _ServiceProviderMainScreenState();
}

class _ServiceProviderMainScreenState
    extends State<ServiceProviderMainScreen> {

  int index = 0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Map submissionStatus = {
    "pending": 0,
    "approved": 0,
    "rejected": 0,
  };

  @override
  void initState() {
    super.initState();

    final userId = SessionService.userId;
    loadSubmissionStatus(userId);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final userId = SessionService.userId;
    loadSubmissionStatus(userId);
  }

  void loadSubmissionStatus(String userId) async {
    try {
      final res = await ApiService.getSubmissionStatus(userId);

      if (!mounted) return;

      if (res == null || res['data'] == null) {
        setState(() {
          submissionStatus = {
            "pending": 0,
            "approved": 0,
            "rejected": 0,
          };
        });
        return;
      }

      final data = res['data'];

      setState(() {
        submissionStatus = {
          "pending": int.tryParse(data['pending'].toString()) ?? 0,
          "approved": int.tryParse(data['approved'].toString()) ?? 0,
          "rejected": int.tryParse(data['rejected'].toString()) ?? 0,
        };
      });

    } catch (e) {
      debugPrint("Submission status error: $e");
    }
  }

  void openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Widget getPage(int index) {
    final userId = SessionService.userId;

    switch (index) {
      case 0:
        return buildHome(userId);
      case 1:
        return SpFacilityListScreen(user_id: userId);
      case 2:
        return ManageSubmissionScreen(user_id: userId);
      default:
        return buildHome(userId);
    }
  }

  Widget buildHome(String userId) {

    final userName =
        SessionService.currentUser?['user_name'] ?? 'User';

    return Stack(
      children: [

        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 12,
                      color: Colors.black26,
                    )
                  ],
                ),
                child: Row(
                  children: [

                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.transparent,
                      child: Icon(Icons.store,
                          size: 30, color: Colors.black),
                    ),

                    const SizedBox(width: 12),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Text("Welcome",
                            style: TextStyle(fontSize: 12)),

                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Text("Service Provider",
                            style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 10,
                      color: Colors.black12,
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Submission Status",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        _statusBox("Pending", submissionStatus["pending"], Colors.orange),
                        _statusBox("Approved", submissionStatus["approved"], Colors.green),
                        _statusBox("Rejected", submissionStatus["rejected"], Colors.red),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddServiceScreen(
                        user_id: SessionService.userId,
                      ),
                    ),
                  );

                  loadSubmissionStatus(SessionService.userId);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: Colors.white),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Add Service",
                              style: TextStyle(color: Colors.white)),
                          Text("Submit new halal service",
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ================= HEADER =================
        Positioned(
          top: 10,
          left: 10,
          child: GestureDetector(
            onTap: openDrawer,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.menu, color: Colors.white),
            ),
          ),
        ),

        // ================= NOTIFICATION BELL (ADDED SAME AS TG) =================
        const Positioned(
          top: 10,
          right: 10,
          child: NotificationBell(
            unreadCount: 0,
          ),
        ),
      ],
    );
  }

  Widget _statusBox(String label, dynamic value, Color color) {
    return Column(
      children: [
        Text(
          "$value",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBackgroundWrapper(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,
        drawer: const AppDrawer(user_role: "sp"),
        body: getPage(index),

        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.75),
              borderRadius: BorderRadius.circular(25),
            ),
            child: BottomNavigationBar(
              currentIndex: index,
              onTap: (i) => setState(() => index = i),
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white60,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: "Home",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.list),
                  label: "Facility",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.upload),
                  label: "Submission",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}