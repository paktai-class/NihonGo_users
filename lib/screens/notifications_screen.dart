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

  // ================= LOAD NOTIFICATIONS =================
  Future<void> loadNotifications() async {
    try {
      final userId = SessionService.userId;

      final res = await ApiService.getNotifications(userId);

      if (!mounted) return;

      setState(() {
        notifications = (res['data'] ?? []) as List;
        isLoading = false;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        notifications = [];
        isLoading = false;
      });
    }
  }

  // ================= REFRESH =================
  Future<void> refresh() async {
    setState(() {
      isLoading = true;
    });
    await loadNotifications();
  }

  // ================= DELETE =================
  Future<void> deleteNotification(String id) async {
    try {
      await ApiService.deleteNotification(id);

      setState(() {
        notifications.removeWhere(
          (n) => n['notification_id'].toString() == id,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Notification deleted")),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to delete notification")),
      );
    }
  }

  // ================= MARK AS READ =================
  Future<void> markAsRead(String id, int index) async {
    try {
      final res = await ApiService.markNotificationRead(
        notificationId: id,
      );

      if (res['status'] == 'success') {
        setState(() {
          notifications[index]['notification_status'] = 'read';
        });
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to mark as read: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              // ================= MAIN CONTENT =================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: refresh,
                        child: notifications.isEmpty
                            ? const Center(
                                child: Text(
                                  "No notifications",
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            : ListView.builder(
                                itemCount: notifications.length,
                                itemBuilder: (context, index) {

                                  final n = notifications[index];
                                  final id = n['notification_id'].toString();
                                  final status = n['notification_status'] ?? '';

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.92),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 8,
                                          offset: Offset(0, 3),
                                        )
                                      ],
                                    ),
                                    child: ListTile(

                                      // ================= TAP =================
                                      onTap: () {
                                        if (status == 'unread') {
                                          markAsRead(id, index);
                                        }
                                      },

                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),

                                      title: Text(
                                        n['notification_title'] ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 6),
                                          Text(n['notification_message'] ?? ''),
                                          const SizedBox(height: 6),

                                          // ================= STATUS =================
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: status == 'unread'
                                                  ? Colors.red.shade50
                                                  : Colors.green.shade50,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: status == 'unread'
                                                    ? Colors.red
                                                    : Colors.green,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      // ================= DELETE =================
                                      trailing: IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          deleteNotification(id);
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
              ),

              // ================= TOP BAR =================
              Positioned(
                top: 10,
                left: 10,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "NOTIFICATIONS",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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