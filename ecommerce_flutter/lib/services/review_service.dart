import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/review.dart';

class ReviewService {
  // Gunakan IP Laptop Anda, port 5002
  final String baseUrl = "http://172.19.96.1:5002";

  Future<List<Review>> getReviews(int productId) async {
    try {
      // Endpoint: /reviews/product/{id}
      final response = await http.get(Uri.parse('$baseUrl/reviews/product/$productId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = json.decode(response.body);
        final List<dynamic> listData = decodedData['data'];
        return listData.map((json) => Review.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching reviews: $e");
      return [];
    }
  }

  Future<bool> addReview(int productId, int rating, String comment) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? userName = prefs.getString('userName');

      final Map<String, dynamic> data = {
        "product_id": productId,
        "user_name": userName ?? "Guest",
        "rating": rating,
        "comment": comment
      };

      // Endpoint POST: /review (Singular)
      final response = await http.post(
        Uri.parse("$baseUrl/review"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      print("Post Response: ${response.body}");
      return response.statusCode == 200;
    } catch (e) {
      print("Error posting review: $e");
      return false;
    }
  }
}