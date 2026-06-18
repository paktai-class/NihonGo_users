import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/global_background_wrapper.dart';

class ServiceDetailScreen extends StatefulWidget {
  final String service_id;

  const ServiceDetailScreen({super.key, required this.service_id});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {

  Map? service;
  List images = [];
  List certificates = [];
  List reviews = [];

  int rating = 5;
  final TextEditingController commentController = TextEditingController();

  bool is_favourite = false;

  @override
  void initState() {
    super.initState();
    loadData();
    loadReviews();
    checkFavourite(); // ✅ NEW
  }

  void loadData() async {
    final res = await ApiService.getServiceDetail(widget.service_id);

    setState(() {
      service = res['service'];
      images = res['images'] ?? [];
      certificates = res['certificates'] ?? [];
    });
  }

  void loadReviews() async {
    final res = await ApiService.getServiceReviews(widget.service_id);

    setState(() {
      reviews = res['data'] ?? [];
    });
  }

  // ================= NEW: CHECK IF ALREADY FAVOURITE =================
  void checkFavourite() async {

    final user = SessionService.currentUser;
    final userId = user?['user_id']?.toString() ?? '';

    if (userId.isEmpty) return;

    final res = await ApiService.checkFavouriteService(
      user_id: userId,
      service_id: widget.service_id,
    );

    if (mounted) {
      setState(() {
        is_favourite = res['is_favourite'] == true;
      });
    }
  }

  // ================= TOGGLE FAVOURITE (REAL DB) =================
  void toggleFavourite() async {

    final user = SessionService.currentUser;

    final userId = user?['user_id']?.toString() ?? '';

    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    final res = await ApiService.toggleFavouriteService(
      user_id: userId,
      service_id: widget.service_id,
    );

    if (res['status'] == 'added') {
      setState(() {
        is_favourite = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to Saved ❤️")),
      );
    }

    if (res['status'] == 'removed') {
      setState(() {
        is_favourite = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Removed from Saved")),
      );
    }
  }

  void submitReview() async {

    final user = SessionService.currentUser;

    final res = await ApiService.addReview(
      service_id: widget.service_id,
      user_id: user?['user_id'].toString() ?? '',
      rating: rating.toString(),
      comment: commentController.text,
    );

    if (res['status'] == 'success') {
      commentController.clear();
      loadReviews();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Review submitted")),
      );
    }
  }

  void openCertificate() {
    if (certificates.isEmpty) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(
              certificates[0],
              fit: BoxFit.contain,

              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 250,
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 60,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Close",
                style: TextStyle(color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> openGoogleMaps() async {

    final lat = service?['latitude'];
    final lng = service?['longitude'];

    if (lat == null ||
        lng == null ||
        lat.toString().isEmpty ||
        lng.toString().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location not available")),
      );

      return;
    }

    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Widget sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black12,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget infoRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? "-",
              style: const TextStyle(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget detailChip(IconData icon, String? text) {
    return Chip(
      backgroundColor: Colors.blue.shade50,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.blue.shade700),
          const SizedBox(width: 6),
          Text(
            text?.toString() ?? "-",
            style: TextStyle(
              color: Colors.blue.shade700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  double get averageRating {
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<double>(0, (sum, r) {
      return sum + (double.tryParse(r['rating']?.toString() ?? '') ?? 0);
    });
    return total / reviews.length;
  }

  String get averageRatingText {
    return reviews.isEmpty ? 'No ratings yet' : averageRating.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {

    if (service == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    String? imageUrl = images.isNotEmpty ? images[0] : null;

    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              ListView(
                children: [

                  SizedBox(
                    height: 240,
                    width: double.infinity,

                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,

                            loadingBuilder:
                                (context, child, loadingProgress) {

                              if (loadingProgress == null) {
                                return child;
                              }

                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },

                            errorBuilder:
                                (context, error, stackTrace) {

                              return Container(
                                color: Colors.grey.shade300,
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          )

                        : Container(
                            color: Colors.grey,

                            child: Center(
                              child: Text(
                                service!['service_name'] ?? '',
                              ),
                            ),
                          ),
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      children: [

                        sectionCard(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                service!['service_name'] ?? '',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.business,
                                    size: 18,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      service!['company_name'] ?? '-',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          averageRatingText,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  if (reviews.isNotEmpty)
                                    Text(
                                      '${reviews.length} reviews',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 13,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  detailChip(Icons.attach_money,
                                      service!['price_range']),
                                  detailChip(Icons.schedule,
                                      service!['availability']),
                                  detailChip(Icons.verified,
                                      service!['certification_body']),
                                  detailChip(Icons.flag,
                                      service!['declared_by']),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                "About this service",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                service!['service_description'] ?? '',
                                style: const TextStyle(height: 1.7),
                              ),
                            ],
                          ),
                        ),

                        sectionCard(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Service Details",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              infoRow(
                                  "Address",
                                  service!['service_address']),
                              infoRow(
                                  "Phone",
                                  service!['phone']),
                              infoRow(
                                  "Email",
                                  service!['email']),
                              infoRow(
                                  "WhatsApp",
                                  service!['whatsapp']),
                              infoRow(
                                  "Certified By",
                                  service!['certification_body']),
                              infoRow(
                                  "Valid Until",
                                  service!['certificate_valid_until']),
                            ],
                          ),
                        ),

                        sectionCard(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Location",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                service!['service_address'] ?? '-',
                                style: const TextStyle(height: 1.5),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Lat: ${service!['latitude']}",
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                        Text(
                                          "Lng: ${service!['longitude']}",
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: openGoogleMaps,
                                    icon: const Icon(Icons.map),
                                    label: const Text("Open Map"),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        sectionCard(
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Certificate",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      service!['certification_body'] ?? '-',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: openCertificate,
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text("View"),
                              ),
                            ],
                          ),
                        ),

                        sectionCard(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              const Text(
                                "Reviews",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.grey.shade300, width: 1),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
                                ),
                                child: DropdownButton<int>(
                                  value: rating,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  items: [1,2,3,4,5]
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text("$e Star"),
                                        ),
                                      )
                                      .toList(),

                                  onChanged: (val) {
                                    setState(() {
                                      rating = val ?? 5;
                                    });
                                  },
                                ),
                              ),

                              TextField(
                                controller: commentController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: "Write your review...",
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: submitReview,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    "Submit Review",
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              ...reviews.map(
                                (r) {
                                  final reviewerName = r['user_name']?.toString() ?? 'Anonymous';
                                  final createdAt = r['created_at']?.toString() ?? '';
                                  final ratingValue = int.tryParse(r['rating']?.toString() ?? '') ?? 0;
                                  final replies = (r['replies'] as List?) ?? [];

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 14),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.04),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            CircleAvatar(
                                              radius: 18,
                                              backgroundColor: Colors.blue.shade200,
                                              child: Text(
                                                reviewerName.isNotEmpty ? reviewerName[0].toUpperCase() : 'A',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    reviewerName,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  if (createdAt.isNotEmpty)
                                                    Text(
                                                      createdAt,
                                                      style: TextStyle(
                                                        color: Colors.grey.shade600,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: List.generate(
                                                5,
                                                (index) => Icon(
                                                  index < ratingValue ? Icons.star : Icons.star_border,
                                                  color: Colors.amber,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          r['comment'] ?? '-',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            height: 1.6,
                                          ),
                                        ),
                                        if (replies.isNotEmpty) ...[
                                          const SizedBox(height: 14),
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green.shade100,
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  child: const Text(
                                                    'Provider reply',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                ...replies.map<Widget>((rep) {
                                                  return Padding(
                                                    padding: const EdgeInsets.only(top: 8),
                                                    child: Text(
                                                      rep['reply_message'] ?? '',
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                        height: 1.5,
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),
                  ),
                ],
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

                      borderRadius:
                          BorderRadius.circular(12),
                    ),

                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 10,
                right: 10,

                child: GestureDetector(
                  onTap: toggleFavourite,

                  child: Container(
                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),

                      borderRadius:
                          BorderRadius.circular(12),
                    ),

                    child: Icon(
                      is_favourite
                          ? Icons.favorite
                          : Icons.favorite_border,

                      color: is_favourite
                          ? Colors.red
                          : Colors.white,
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