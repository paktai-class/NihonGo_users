import 'package:flutter/material.dart';
import '../../widgets/global_background_wrapper.dart';
import 'knowledge_list_by_category.dart';

class HalalKnowledgeScreen extends StatefulWidget {
  const HalalKnowledgeScreen({super.key});

  @override
  State<HalalKnowledgeScreen> createState() => _HalalKnowledgeScreenState();
}

class _HalalKnowledgeScreenState extends State<HalalKnowledgeScreen> {

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void openCategory(BuildContext context, String id, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KnowledgeListByCategory(
          category_id: id,
          title: title,
        ),
      ),
    );
  }

  Widget card(String title, String emoji, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.95), color.withOpacity(0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, 10),
              color: color.withOpacity(0.28),
            )
          ],
          border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white70),
          ],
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

        body: SafeArea(
          child: Stack(
            children: [

              // ================= CONTENT =================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 70, 16, 16),
                child: Column(
                  children: [

                    card("Food", "🍛", Colors.orange,
                        () => openCategory(context, "1", "Food")),

                    card("Activities", "🕌", Colors.green,
                        () => openCategory(context, "2", "Activities")),

                    card("Prayer", "🕌", Colors.blue,
                        () => openCategory(context, "3", "Prayer")),
                  ],
                ),
              ),

              // ================= HEADER =================
              Positioned(
                top: 10,
                left: 10,
                child: Row(
                  children: [

                    GestureDetector(
                      onTap: () =>
                          _scaffoldKey.currentState?.openDrawer(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.menu,
                            color: Colors.white),
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Text(
                      "KNOWLEDGE",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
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