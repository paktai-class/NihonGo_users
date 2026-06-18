import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';
import 'knowledge_detail_screen.dart';

class KnowledgeListByCategory extends StatefulWidget {

  final String category_id;
  final String title;

  const KnowledgeListByCategory({
    super.key,
    required this.category_id,
    required this.title,
  });

  @override
  State<KnowledgeListByCategory> createState() =>
      _KnowledgeListByCategoryState();
}

class _KnowledgeListByCategoryState extends State<KnowledgeListByCategory> {

  List knowledge = [];
  bool isLoading = true;
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();
  final List<Color> cardColors = [
    const Color.fromARGB(244, 67, 98, 255),
    const Color(0xFFFA7F72),
    const Color(0xFF58D9C8),    
    const Color(0xFF8F9BFF),
    const Color(0xFFF9CB80),
    const Color(0xFF7ED957),
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {

    setState(() => isLoading = true);

    final res = await ApiService.getKnowledgeByCategory(
      widget.category_id,
    );

    setState(() {
      knowledge = res['data'] ?? [];
      isLoading = false;
    });
  }

  // ================= SHORT TEXT FUNCTION =================
  String shortText(String text, {int limit = 120}) {
    if (text.length <= limit) return text;
    return text.substring(0, limit);
  }

  Widget knowledgeCard(Map k, Color bgColor) {

    String fullText = k['knowledge_content'] ?? "";
    String previewText = shortText(fullText);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => KnowledgeDetailScreen(
              knowledge_id: k['knowledge_id'].toString(),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgColor.withOpacity(0.95), bgColor.withOpacity(0.72)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, 10),
              color: bgColor.withOpacity(0.25),
            )
          ],
          border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Knowledge',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              k['knowledge_title'] ?? '',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              previewText,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                height: 1.5,
              ),
            ),
            if (fullText.length > 120) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KnowledgeDetailScreen(
                          knowledge_id: k['knowledge_id'].toString(),
                        ),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  child: const Text("See More"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredKnowledge = knowledge.where((k) {
      final title = (k['knowledge_title'] ?? '').toString().toLowerCase();
      final content = (k['knowledge_content'] ?? '').toString().toLowerCase();
      final query = searchQuery.toLowerCase();
      return query.isEmpty || title.contains(query) || content.contains(query);
    }).toList();

    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              // ================= CONTENT =================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 70, 16, 16),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredKnowledge.isEmpty
                        ? const Center(
                            child: Text(
                              "No knowledge found in this category",
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : Column(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: TextField(
                                  controller: searchController,
                                  onChanged: (value) {
                                    setState(() => searchQuery = value);
                                  },
                                  decoration: InputDecoration(
                                    hintText: "Search knowledge",
                                    prefixIcon: const Icon(Icons.search),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: filteredKnowledge.length,
                                  itemBuilder: (context, index) {
                                    final bgColor = cardColors[index % cardColors.length];
                                    return knowledgeCard(filteredKnowledge[index], bgColor);
                                  },
                                ),
                              ),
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
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Text(
                      widget.title.toUpperCase(),
                      style: const TextStyle(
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