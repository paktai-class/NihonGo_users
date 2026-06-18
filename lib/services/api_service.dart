import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.167.163.168/nihongo_api/";

  static String resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return "";
    if (path.startsWith("http")) return path;
    return "$baseUrl$path";
  }

  static Future login({
    required String user_email,
    required String user_password,
  }) async {
    final res = await http.post(
      Uri.parse("${baseUrl}login.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_email": user_email,
        "user_password": user_password,
      }),
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);

      if (decoded is Map<String, dynamic> && decoded['status'] == 'success') {
        final user = decoded['user'];
        if (user is Map<String, dynamic> && user['profile_image'] != null) {
          user['profile_image'] = resolveImageUrl(user['profile_image'].toString());
        }
      }

      return decoded;
    } else {
      return {"success": false, "error": "Request failed"};
    }
  }

  static Future register(Map data) async {
    // Send as form-encoded body to match PHP `$_POST` handling in register.php
    final res = await http.post(
      Uri.parse("${baseUrl}register.php"),
      body: data.map((k, v) => MapEntry(k.toString(), v.toString())),
    );

    return jsonDecode(res.body);
  }

  static Future getCategories() async {
    final res = await http.get(Uri.parse("${baseUrl}get_categories.php"));
    return jsonDecode(res.body);
  }

  static Future getServices() async {
    final res = await http.get(Uri.parse("${baseUrl}get_services.php"));
    return jsonDecode(res.body);
  }

  static Future searchServices({
    required String search,
    required String category_id,
  }) async {
    final uri = Uri.parse("${baseUrl}get_services.php").replace(queryParameters: {
      if (search.isNotEmpty) 'search': search,
      if (category_id.isNotEmpty) 'category_id': category_id,
    });
    final res = await http.get(uri);
    return jsonDecode(res.body);
  }

  static Future getMyServices(String userId) async {

    final res = await http.post(
    Uri.parse("${baseUrl}get_my_services.php"),
    body: {
      "user_id": userId,
    },
  );

    return jsonDecode(res.body);
  }

  static Future submitService({
    required String user_id,
    required String category_id,
    required String service_name,
    required String service_description,
    required String service_address,

    String? image_path,
    String? file_path,

    String? company_name,
    String? registration_number,
    String? price_range,
    String? availability,
    String? latitude,
    String? longitude,
    String? phone,
    String? email,
    String? whatsapp,
    String? certification_body,
    String? certificate_valid_until,
    String? declared_by,
  }) async {

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("${baseUrl}submit_service.php"),
    );

    // ================= REQUIRED FIELDS =================
    request.fields['user_id'] = user_id;
    request.fields['category_id'] = category_id;
    request.fields['service_name'] = service_name;
    request.fields['service_description'] = service_description;
    request.fields['service_address'] = service_address;

    // ================= OPTIONAL FIELDS =================
    request.fields['company_name'] = company_name ?? "";
    request.fields['registration_number'] = registration_number ?? "";
    request.fields['price_range'] = price_range ?? "";
    request.fields['availability'] = availability ?? "";
    request.fields['latitude'] = latitude ?? "";
    request.fields['longitude'] = longitude ?? "";
    request.fields['phone'] = phone ?? "";
    request.fields['email'] = email ?? "";
    request.fields['whatsapp'] = whatsapp ?? "";
    request.fields['certification_body'] = certification_body ?? "";
    request.fields['certificate_valid_until'] = certificate_valid_until ?? "";
    request.fields['declared_by'] = declared_by ?? "";

    // ================= IMAGE UPLOAD =================
    if (image_path != null && image_path.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath(
          "service_image",
          image_path,
        ),
      );
    }

    // ================= CERTIFICATE FILE =================
    // IMPORTANT: backend currently ignores this, but kept for future use
    if (file_path != null && file_path.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath(
          "certificate",
          file_path,
        ),
      );
    }

    // ================= SEND REQUEST =================
    var response = await request.send();
    var result = await http.Response.fromStream(response);

    // ================= DEBUG OUTPUT =================
    print("STATUS: ${result.statusCode}");
    print("BODY: ${result.body}");

    // ================= SAFE JSON PARSE =================
    try {
      final decoded = jsonDecode(result.body);

      // extra safety check (prevents silent backend HTML)
      if (decoded is Map<String, dynamic>) {
        return decoded;
      } else {
        return {
          "status": "error",
          "message": "invalid_response_format",
          "raw": result.body
        };
      }
    } catch (e) {
      return {
        "status": "error",
        "message": "invalid_json_from_server",
        "error": e.toString(),
        "raw": result.body
      };
    }
  }

    static Future updateService({
      required String service_id,
      required String user_id,
      required String category_id,
      required String service_name,
      required String service_description,
      required String service_address,
    }) async {

    final res = await http.post(
      Uri.parse("${baseUrl}update_service.php"),
      body: {
        "service_id": service_id,
        "user_id": user_id,
        "category_id": category_id,
        "service_name": service_name,
        "service_description": service_description,
        "service_address": service_address,
      },
    );

    return jsonDecode(res.body);
  }

  static Future deleteService({
    required String service_id,
    required String user_id,
  }) async {

    final res = await http.post(
      Uri.parse("${baseUrl}delete_service.php"),
      body: {
        "service_id": service_id,
        "user_id": user_id,
      },
    );

    return jsonDecode(res.body);
  }

  static Future addPost({
    required String user_id,
    required String post_content,
  }) async {

    final res = await http.post(
      Uri.parse("${baseUrl}cloud/add_post.php"),
      body: {
        "user_id": user_id,
        "post_content": post_content,
      },
    );

    return jsonDecode(res.body);
  }

  static Future getPosts() async {

    final res = await http.get(
      Uri.parse("${baseUrl}cloud/get_posts.php"),
    );

    return jsonDecode(res.body);
  }

  static Future getHalalKnowledge() async {

    final res = await http.get(
      Uri.parse("${baseUrl}get_halal_knowledge.php"),
    );

    return jsonDecode(res.body);
  }

  static Future getKnowledgeByCategory(String categoryId) async {

    final res = await http.get(
      Uri.parse("${baseUrl}get_knowledge_by_category.php?category_id=$categoryId"),
    );

    return jsonDecode(res.body);
  }

  static Future getServiceDetail(String serviceId) async {

    final res = await http.get(
      Uri.parse("${baseUrl}get_service_detail.php?service_id=$serviceId"),
    );

    return jsonDecode(res.body);
  }

  static Future updateProfile(Map data) async {
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("${baseUrl}update_profile.php"),
    );

    request.fields['user_id'] = data['user_id'].toString();
    request.fields['user_name'] = data['user_name'];
    request.fields['user_email'] = data['user_email'];
    request.fields['user_phone'] = data['user_phone'];

    if (data['profile_image'] != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'profile_image',
          data['profile_image'],
        ),
      );
    }

    var response = await request.send();
    var result = await response.stream.bytesToString();

    return jsonDecode(result);
  }
  
  static Future getServiceCategories() async {

    final res = await http.get(
      Uri.parse("${baseUrl}get_service_categories.php"),
    );

    print(res.body);

    return jsonDecode(res.body);
  }

  static Future updateServiceImage({
    required String service_id,
    required String image_path,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("${baseUrl}update_service_image.php"),
    );

    request.fields['service_id'] = service_id;

    request.files.add(
      await http.MultipartFile.fromPath('image', image_path),
    );

    var response = await request.send();
    var result = await response.stream.bytesToString();

    return jsonDecode(result);
  }
  
  static Future getSubmissionStatus(String userId) async {
    var url = Uri.parse("$baseUrl/get_submission_status.php");

    var res = await http.post(url, body: {
      "user_id": userId.toString(), // FORCE STRING
    });

    print("STATUS RESPONSE: ${res.body}");

    return jsonDecode(res.body);
  }

  static Future getServiceReviews(String serviceId) async {
    final res = await http.get(
      Uri.parse("${baseUrl}get_service_reviews.php?service_id=$serviceId"),
    );

    return jsonDecode(res.body);
  }

  static Future addReview({
    required String service_id,
    required String user_id,
    required String rating,
    required String comment,
  }) async {
    final res = await http.post(
      Uri.parse("${baseUrl}add_review.php"),
      body: {
        "service_id": service_id,
        "user_id": user_id,
        "rating": rating,
        "comment": comment,
      },
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> addReviewReply({
    required String review_id,
    required String user_id,
    required String reply_message,
  }) async {

    final res = await http.post(
      Uri.parse("${baseUrl}add_review_reply.php"),
      body: {
        "review_id": review_id,
        "user_id": user_id,
        "reply_message": reply_message,
      },
    );

    try {
      return jsonDecode(res.body);
    } catch (e) {
      return {
        "status": "error",
        "message": "invalid_response"
      };
    }
  }

  static Future getKnowledgeDetail(String knowledgeId) async {
    final res = await http.get(
      Uri.parse("${baseUrl}get_knowledge_detail.php?knowledge_id=$knowledgeId"),
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getNotifications(String userId) async {
    final res = await http.post(
      Uri.parse('${baseUrl}get_notifications.php'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      },
      body: {
        'user_id': userId,
      },
    );

    if (res.statusCode != 200) {
      throw Exception('HTTP Error: ${res.statusCode}');
    }

    try {
      final decoded = jsonDecode(res.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        "status": "error",
        "data": []
      };

    } catch (e) {
      throw Exception('JSON parse error: ${res.body}');
    }
  }

  static int getUnreadCountFromList(List notifications) {
    int count = 0;

    for (var n in notifications) {
      if ((n['notification_status'] ?? '') == 'unread') {
        count++;
      }
    }

    return count;
  }

  static Future getUserFavourites(String userId) async {

    final res = await http.post(
      Uri.parse("${baseUrl}get_user_favourites.php"),
      body: {
        "user_id": userId,
      },
    );

    return jsonDecode(res.body);
  }

  static Future addFavourite({
    required String user_id,
    required String item_id,
    required String item_type,
  }) async {

    final res = await http.post(
      Uri.parse("${baseUrl}add_favourite.php"),
      body: {
        "user_id": user_id,
        "item_id": item_id,
        "item_type": item_type,
      },
    );

    return jsonDecode(res.body);
  }
  
  static Future checkFavouriteService({
    required String user_id,
    required String service_id,
  }) async {

    final response = await http.post(
      Uri.parse("$baseUrl/check_favourite_service.php"),
      body: {
        "user_id": user_id,
        "service_id": service_id,
      },
    );

    return jsonDecode(response.body);
  }

  static Future toggleFavouriteService({
    required String user_id,
    required String service_id,
  }) async {

    final response = await http.post(
      Uri.parse("$baseUrl/toggle_favourite_service.php"),
      body: {
        "user_id": user_id,
        "service_id": service_id,
      },
    );

    return jsonDecode(response.body);
  }

  static Future getFavouriteServices({
    required String user_id,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/get_favourite_services.php"),
      body: {
        "user_id": user_id,
      },
    );

    return jsonDecode(response.body);
  }

  static Future getServiceStatusFeed() async {
    final url = Uri.parse("$baseUrl/get_service_status_feed.php");

    final response = await http.get(url);

    return jsonDecode(response.body);
  }

  static Future deleteNotification(String id) async {
    final res = await http.post(
      Uri.parse('${baseUrl}delete_notification.php'),
      body: {
        'notification_id': id, // MUST MATCH PHP
      },
    );

    return jsonDecode(res.body);
  }

    static Future<Map<String, dynamic>> markNotificationRead({
    required String notificationId,
  }) async {
    final res = await http.post(
      Uri.parse('${baseUrl}mark_notification_read.php'),
      body: {
        'notification_id': notificationId,
      },
    );

    return jsonDecode(res.body);
  }

  static Future getApprovedServices() async {

    final res = await http.get(
      Uri.parse("${baseUrl}get_approved_services.php"),
    );

    if (res.statusCode != 200) {
      return {
        "success": false,
        "data": [],
        "error": "HTTP ${res.statusCode}"
      };
    }

    try {
      return jsonDecode(res.body);
    } catch (e) {
      return {
        "success": false,
        "data": [],
        "error": "Invalid JSON response"
      };
    }
  }

  

}