import 'package:flutter/material.dart';
import 'package:ecommerce_flutter/models/user.dart';
import 'package:ecommerce_flutter/services/user_service.dart';

class UserDetailScreen extends StatelessWidget {
  final int id;

  const UserDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail User"),
        centerTitle: true,
        elevation: 1,
      ),

      body: FutureBuilder<ModelUser>(
        future: UserService.getUserById(id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                "User tidak ditemukan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            );
          }

          final user = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Avatar
                    Center(
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.blue.shade100,
                        child: const Icon(Icons.person, size: 50, color: Colors.blue),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ID
                    _infoTile(
                      icon: Icons.key,
                      title: "ID",
                      value: user.id.toString(),
                    ),

                    const SizedBox(height: 12),

                    // Nama
                    _infoTile(
                      icon: Icons.person,
                      title: "Nama",
                      value: user.name,
                    ),

                    const SizedBox(height: 12),

                    // Email
                    _infoTile(
                      icon: Icons.email,
                      title: "Email",
                      value: user.email,
                    ),

                    const SizedBox(height: 12),

                    // Role
                    _infoTile(
                      icon: Icons.badge,
                      title: "Role",
                      value: user.role,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Widget kecil untuk tiap row informasi
  Widget _infoTile({required IconData icon, required String title, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 26, color: Colors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500)),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
