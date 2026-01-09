import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecommerce_flutter/models/user.dart';

class UserService {
  static String baseUrl = "http://172.19.96.1:3001";

  // GET ALL USERS
  static Future<List<ModelUser>> getUsers() async {
    final response = await http.get(Uri.parse("$baseUrl/users"));

    if (response.statusCode == 200) {
      return modelUserFromJson(response.body);
    } else {
      throw Exception("Failed to load users");
    }
  }

  // GET DETAIL USER
  static Future<ModelUser> getUserById(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/users/$id"));

    if (response.statusCode == 200) {
      return ModelUser.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to load user detail");
    }
  }

  // POST USER
  static Future<bool> addUser(String name, String email, String role) async {
    final response = await http.post(
      Uri.parse("$baseUrl/users"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "role": role,
      }),
    );

    return response.statusCode == 201;
  }
}
