import 'package:flutter/material.dart';
import '../../widgets/global_background_wrapper.dart';

class FavouriteKnowledgeScreen extends StatefulWidget {
  const FavouriteKnowledgeScreen({super.key});

  @override
  State<FavouriteKnowledgeScreen> createState() =>
      _FavouriteKnowledgeScreenState();
}

class _FavouriteKnowledgeScreenState extends State<FavouriteKnowledgeScreen> {

  List favourites = []; // later connect storage / API

  @override
  void initState() {
    super.initState();

    // ================= PLACEHOLDER =================
    // TODO: replace with API call later
    // loadFavourites();
  }

  // Future<void> loadFavourites() async {
  //   final res = await ApiService.getFavourites();
  //   setState(() {
  //     favourites = res['data'] ?? [];
  //   });
  // }

  @override
  Widget build(BuildContext context) {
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            Icon(
                              Icons.favorite_border,
                              color: Colors.white,
                              size: 60,
                            ),

                            SizedBox(height: 10),

                            Text(
                              "No favourites yet ❤️",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              "Tap the ❤️ button to save items",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: favourites.length,
                        itemBuilder: (context, index) {

                          final k = favourites[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.92),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 6,
                                  color: Colors.black12,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(
                                  k['title'] ?? 'No title',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  k['description'] ?? '',
                                  style: const TextStyle(fontSize: 13),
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