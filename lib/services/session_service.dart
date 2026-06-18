import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SessionService {

  static Map<String, dynamic>? currentUser;

  static void setUser(Map<String, dynamic> user) {
    currentUser = user;
  }

  static String get userId {
    return currentUser?['user_id'].toString() ?? '';
  }

  static String get userRole {
    return currentUser?['user_role'].toString() ?? '';
  }

  // ================= ADD THIS =================
  static List favourite_facilities = [];

  static void setFavourites(List list) {
    favourite_facilities = list;
  }

  static void addFavourite(Map<String, dynamic> item) {
    favourite_facilities.add(item);
  }

  static void removeFavourite(String serviceId) {
    favourite_facilities.removeWhere((e) =>
        e['service_id'].toString() == serviceId.toString());
  }

  // ================= LOGOUT =================
  static void logout(BuildContext context) {
    currentUser = null;
    favourite_facilities = [];

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/role',
      (route) => false,
    );
  }

  // Register FCM token with backend
  static Future<bool> registerFcmToken(String token) async {
    try {
      // Update this URL to your backend endpoint that stores the token
      final url = Uri.parse('https://your-server/nihongo_api/register_fcm_token.php');
      final resp = await http.post(url, body: {
        'user_id': userId,
        'fcm_token': token,
      });
      return resp.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}