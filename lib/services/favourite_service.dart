class FavouriteService {

  static List<Map<String, dynamic>> knowledge_favourites = [];
  static List<Map<String, dynamic>> service_favourites = [];

  // ================= KNOWLEDGE =================
  static void toggleKnowledge(Map<String, dynamic> item) {

    final exists = knowledge_favourites.any(
      (e) => e['knowledge_id'] == item['knowledge_id'],
    );

    if (exists) {
      knowledge_favourites.removeWhere(
        (e) => e['knowledge_id'] == item['knowledge_id'],
      );
    } else {
      knowledge_favourites.add(item);
    }
  }

  static bool isKnowledgeFav(String id) {
    return knowledge_favourites.any(
      (e) => e['knowledge_id'].toString() == id,
    );
  }

  // ================= SERVICE =================
  static void toggleService(Map<String, dynamic> item) {

    final exists = service_favourites.any(
      (e) => e['service_id'] == item['service_id'],
    );

    if (exists) {
      service_favourites.removeWhere(
        (e) => e['service_id'] == item['service_id'],
      );
    } else {
      service_favourites.add(item);
    }
  }

  static bool isServiceFav(String id) {
    return service_favourites.any(
      (e) => e['service_id'].toString() == id,
    );
  }
}