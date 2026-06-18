import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/global_background_wrapper.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {

  List notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  void loadNotifications() async {

    try {
      final userId = SessionService.userId;

      final res = await ApiService.getNotifications(userId);

      setState(() {
        notifications = res['data'] ?? [];
        isLoading = false;
      });

    } catch (e) {
      setState(() {
        isLoading = false;
      });

      debugPrint("Notification error: $e");
    }
  }

  Widget buildNotificationCard(Map n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            n['title'] ?? 'Notification',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            n['message'] ?? '',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              n['created_at'] ?? '',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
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
          title: const Text("Notifications"),
          backgroundColor: Colors.black.withOpacity(0.8),
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        body: isLoading
            ? const Center(child: CircularProgressIndicator())

            : notifications.isEmpty
                ? const Center(
                    child: Text(
                      "No notifications yet",
                      style: TextStyle(color: Colors.white),
                    ),
                  )

                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        return buildNotificationCard(notifications[index]);
                      },
                    ),
                  ),
      ),
    );
  }
}
