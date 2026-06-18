import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/global_background_wrapper.dart';

class SpServiceDetailScreen extends StatefulWidget {
  final String service_id;

  const SpServiceDetailScreen({super.key, required this.service_id});

  @override
  State<SpServiceDetailScreen> createState() =>
      _SpServiceDetailScreenState();
}

class _SpServiceDetailScreenState extends State<SpServiceDetailScreen> {

  Map service = {};
  List images = [];
  List reviews = [];

  Map<String, TextEditingController> replyControllers = {};

  bool is_loading = true;

  @override
  void initState() {
    super.initState();
    loadDetail();
    loadReviews();
  }

  @override
  void dispose() {
    for (var c in replyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void loadDetail() async {
    try {
      final res = await ApiService.getServiceDetail(widget.service_id);

      if (!mounted) return;

      setState(() {
        service = res['service'] ?? {};
        images = res['images'] ?? [];
        is_loading = false;
      });
    } catch (e) {
      setState(() {
        is_loading = false;
      });
    }
  }

  void loadReviews() async {
    try {
      final res = await ApiService.getServiceReviews(widget.service_id);

      if (!mounted) return;

      setState(() {
        reviews = res['data'] ?? [];
      });
    } catch (e) {
      setState(() {
        reviews = [];
      });
    }
  }

  void sendReply(String reviewId) async {

    final controller = replyControllers[reviewId];

    if (controller == null) return;

    final message = controller.text.trim();
    if (message.isEmpty) return;

    final userId = SessionService.userId;

    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    try {
      final res = await ApiService.addReviewReply(
        review_id: reviewId.toString(),
        user_id: userId.toString(),
        reply_message: message,
      );

      controller.clear();
      loadReviews();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? "Reply sent")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to send reply")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    if (is_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text("Service Detail"),
        ),

        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image carousel with title overlay
              if (images.isEmpty)
                Container(
                  height: 220,
                  color: Colors.grey.shade200,
                  child: const Center(child: Text("No images uploaded")),
                )
              else
                SizedBox(
                  height: 260,
                  child: Stack(
                    children: [
                      PageView(
                        children: images.map<Widget>((img) {
                          return Image.network(
                            img,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                child: const Center(
                                  child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.black.withOpacity(0.6), Colors.black.withOpacity(0.2)],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service['service_name'] ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                service['company_name'] ?? '',
                                style: TextStyle(color: Colors.white.withOpacity(0.9)),
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header info card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.blue.shade200,
                            child: Text(
                              (service['company_name'] ?? 'S').toString().isNotEmpty
                                  ? service['company_name'][0].toUpperCase()
                                  : 'S',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service['service_name'] ?? '',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  service['company_name'] ?? '',
                                  style: TextStyle(color: Colors.grey.shade700),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.star, color: Colors.amber, size: 16),
                                        const SizedBox(width: 6),
                                        Text(
                                          reviews.isEmpty
                                              ? '-'
                                              : (reviews.fold<double>(0.0, (s, r) => s + (double.tryParse(r['rating']?.toString() ?? '') ?? 0.0)) / (reviews.length)).toStringAsFixed(2),
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Contact & details card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(child: Text(service['service_address'] ?? '-')),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 16, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(child: Text(service['phone'] ?? '-')),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.email, size: 16, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(child: Text(service['email'] ?? '-')),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    const SizedBox(height: 12),

                    const Text(
                      'Reviews',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    reviews.isEmpty
                        ? const Text('No reviews yet')
                        : Column(
                            children: reviews.map((r) {
                              final reviewId = r['review_id'].toString();
                              if (!replyControllers.containsKey(reviewId)) {
                                replyControllers[reviewId] = TextEditingController();
                              }
                              final replies = (r['replies'] as List?) ?? [];

                              final reviewer = r['user_name'] ?? 'Anonymous';
                              final createdAt = r['created_at'] ?? '';
                              final ratingValue = int.tryParse(r['rating']?.toString() ?? '') ?? 0;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6)],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(radius: 16, backgroundColor: Colors.blue.shade200, child: Text(reviewer[0].toUpperCase())),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(reviewer, style: const TextStyle(fontWeight: FontWeight.bold)),
                                              if ((createdAt ?? '').toString().isNotEmpty) Text(createdAt.toString(), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                        Row(children: List.generate(5, (i) => Icon(i < ratingValue ? Icons.star : Icons.star_border, color: Colors.amber, size: 16))),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(r['comment'] ?? ''),
                                    if (replies.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: replies.map<Widget>((rep) => Padding(padding: const EdgeInsets.only(top:8.0), child: Text(rep['reply_message'] ?? ''))).toList()),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: replyControllers[reviewId],
                                            decoration: InputDecoration(
                                              hintText: 'Write reply...',
                                              filled: true,
                                              fillColor: Colors.white,
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(icon: const Icon(Icons.send), onPressed: () => sendReply(reviewId)),
                                      ],
                                    )
                                  ],
                                ),
                              );
                            }).toList(),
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