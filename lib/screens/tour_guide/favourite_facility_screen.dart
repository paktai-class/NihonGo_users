import 'package:flutter/material.dart';
import '../../services/session_service.dart';
import '../../widgets/global_background_wrapper.dart';

class FavouriteFacilityScreen extends StatefulWidget {
  const FavouriteFacilityScreen({super.key});

  @override
  State<FavouriteFacilityScreen> createState() =>
      _FavouriteFacilityScreenState();
}

class _FavouriteFacilityScreenState extends State<FavouriteFacilityScreen> {

  @override
  Widget build(BuildContext context) {

    final favourites = SessionService.favourite_facilities;

    return GlobalBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Stack(
            children: [

              // ================= CONTENT =================
              Padding(
                padding: const EdgeInsets.all(16),
                child: favourites.isEmpty
                    ? const Center(
                        child: Text(
                          "No saved facilities yet ❤️",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: favourites.length,
                        itemBuilder: (context, index) {

                          final item = favourites[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.92),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                // ================= NAME =================
                                Text(
                                  item['service_name'] ?? 'No Name',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // ================= ADDRESS =================
                                Text(
                                  item['service_address'] ?? '-',
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // ================= REMOVE BUTTON =================
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () {
                                      setState(() {
                                        SessionService.favourite_facilities
                                            .removeWhere((e) =>
                                                e['service_id'].toString() ==
                                                item['service_id'].toString());
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    label: const Text(
                                      "Remove",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ),

                              ],
                            ),
                          );
                        },
                      ),
              ),

              // ================= BACK BUTTON =================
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