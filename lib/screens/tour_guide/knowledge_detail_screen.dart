import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/global_background_wrapper.dart';

class KnowledgeDetailScreen extends StatefulWidget {

  final String knowledge_id;

  const KnowledgeDetailScreen({
    super.key,
    required this.knowledge_id,
  });

  @override
  State<KnowledgeDetailScreen> createState() =>
      _KnowledgeDetailScreenState();
}

class _KnowledgeDetailScreenState extends State<KnowledgeDetailScreen> {

  Map data = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  void loadDetail() async {
    final res = await ApiService.getKnowledgeDetail(widget.knowledge_id);

    setState(() {
      data = res['data'] ?? {};
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [

                    // ================= SCROLL FIX HERE =================
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 70, 16, 16),
                      child: SingleChildScrollView(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // ================= IMAGE =================
                              if (data['knowledge_image'] != null &&
                                  data['knowledge_image']
                                      .toString()
                                      .isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  height: 200,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    image: DecorationImage(
                                      fit: BoxFit.cover,
                                      image: NetworkImage(
                                        "http://10.167.163.168/nihongo_api/${data['knowledge_image']}",
                                      ),
                                    ),
                                  ),
                                ),

                              // ================= TITLE =================
                              Text(
                                data['knowledge_title'] ?? '',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 12),

                              // ================= CONTENT =================
                              Text(
                                data['knowledge_content'] ?? '',
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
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
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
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
                    ),

                  ],
                ),
        ),
      ),
    );
  }
}