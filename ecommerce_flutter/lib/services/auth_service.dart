import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Ganti URL sesuai IP kamu (backend running)
  final String baseUrl = "http://172.19.96.1:3001/auth";

  // ==========================================================
  // 1. REGISTER (TETAP ADA)
  // ==========================================================
  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        print('Register Gagal: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error Register: $e');
      return false;
    }
  }

  // ==========================================================
  // 2. LOGIN (DITAMBAH SIMPAN ID USER)
  // ==========================================================
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();

        // --- BAGIAN INI PENTING UNTUK PROFIL ---
        // Kita simpan Token, ID, Nama, dan Email ke memori HP
        await prefs.setString('token', data['token'] ?? '');

        // Pastikan backend mengirim object 'user' berisi id, name, email
        if (data['user'] != null) {
          await prefs.setInt('userId', data['user']['id']);
          await prefs.setString('userName', data['user']['name']);
          await prefs.setString('userEmail', data['user']['email']);
        }
        // ----------------------------------------

        return true;
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  // ==========================================================
  // 3. UPDATE PROFILE (INI YANG BARU)
  // ==========================================================
  Future<bool> updateProfile(int userId, String name, String email) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email
        }),
      );

      // Cek apakah response 200 (OK)
      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userName', name);
        await prefs.setString('userEmail', email);
        return true;
      }
      print("Server error: ${response.body}");
      return false;
    } catch (e) {
      print("Update Profile Error: $e");
      return false;
    }
  }

  // ==========================================================
  // 4. LOGOUT
  // ==========================================================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Hapus semua data sesi di HP
  }
}