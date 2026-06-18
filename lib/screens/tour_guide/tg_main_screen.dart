import 'package:flutter/material.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/global_background_wrapper.dart';
import '../../widgets/notification_bell.dart';
import '../../services/api_service.dart';

import 'cloud_screen.dart';
import 'halal_knowledge_screen.dart';
import 'home_screen.dart';
import 'services_page.dart';

class TourGuideMainScreen extends StatefulWidget {
  final String user_id;

  const TourGuideMainScreen({
    super.key,
    required this.user_id,
  });

  @override
  State<TourGuideMainScreen> createState() => _TourGuideMainScreenState();
}

class _TourGuideMainScreenState extends State<TourGuideMainScreen> {

  int index = 0;

  late final List<Widget> pages;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int unreadCount = 0;
  bool isLoadingNotif = false;

  @override
  void initState() {
    super.initState();

    pages = [
      HomeScreen(user_id: widget.user_id),
      const HalalKnowledgeScreen(),
      const ServicesPage(),
      CloudScreen(user_id: widget.user_id),
    ];

    loadNotifications();
  }

  // ================= LOAD NOTIFICATIONS =================
  void loadNotifications() async {
    try {
      setState(() {
        isLoadingNotif = true;
      });

      final res = await ApiService.getNotifications(widget.user_id);

      if (!mounted) return;

      setState(() {
        unreadCount = res['unread_count'] ?? 0;
        isLoadingNotif = false;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        unreadCount = 0;
        isLoadingNotif = false;
      });
    }
  }

  void onTabChanged(int i) {
    setState(() => index = i);
  }

  void openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Widget buildTabIcon({
    required IconData icon,
    required int tabIndex,
  }) {
    final bool isActive = index == tabIndex;

    return GestureDetector(
      onTap: () => onTabChanged(tabIndex),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive
              ? Colors.black.withOpacity(0.8)
              : Colors.black.withOpacity(0.3),
          boxShadow: const [
            BoxShadow(
              blurRadius: 10,
              color: Colors.black38,
            )
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBackgroundWrapper(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,

        drawer: const AppDrawer(user_role: "tg"),

        body: SafeArea(
          child: Stack(
            children: [

              // ================= PAGE =================
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: SizedBox(
                  key: ValueKey(index),
                  width: double.infinity,
                  height: double.infinity,
                  child: pages[index],
                ),
              ),

              // ================= BURGER =================
              Positioned(
                top: 10,
                left: 10,
                child: GestureDetector(
                  onTap: openDrawer,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.menu,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // ================= NOTIFICATION BELL =================
              Positioned(
                top: 10,
                right: 10,
                child: NotificationBell(
                  unreadCount: unreadCount,
                ),
              ),
            ],
          ),
        ),

        // ================= FLOATING NAV =================
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(bottom: 10, left: 20, right: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              buildTabIcon(icon: Icons.home, tabIndex: 0),
              buildTabIcon(icon: Icons.menu_book, tabIndex: 1),
              buildTabIcon(icon: Icons.store, tabIndex: 2),
              buildTabIcon(icon: Icons.cloud, tabIndex: 3),

            ],
          ),
        ),
      ),
    );
  }
}