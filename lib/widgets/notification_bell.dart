import 'package:flutter/material.dart';
import '../screens/notifications_screen.dart';

class NotificationBell extends StatelessWidget {
  final int unreadCount;
  final Future<void> Function()? onRefresh;

  const NotificationBell({
    super.key,
    this.unreadCount = 0,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const NotificationsScreen(),
          ),
        );

        // refresh parent badge after returning
        if (onRefresh != null) {
          await onRefresh!();
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [

          // ================= ICON =================
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications,
              color: Colors.white,
            ),
          ),

          // ❌ BADGE REMOVED (NO NUMBER DISPLAY)
        ],
      ),
    );
  }
}