import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../services/review_service.dart';
import '../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ReviewService _reviewService = ReviewService();
  late Future<List<Review>> _reviews;
  final TextEditingController _commentCtrl = TextEditingController();
  int _selectedRating = 5;

  // Warna Tema Sesuai Aplikasi Anda
  final Color primaryPurple = const Color(0xFF7B61FF);
  final Color lightPurple = const Color(0xFF9B84FF);

  @override
  void initState() {
    super.initState();
    _refreshReviews();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  // Fungsi untuk mengambil ulang data review dari server
  void _refreshReviews() {
    setState(() {
      _reviews = _reviewService.getReviews(widget.product.id);
    });
  }

  // Fungsi Submit Review ke Backend FastAPI
  void _submitReview() async {
    if (_commentCtrl.text.isEmpty) return;

    // Pastikan mengirim field yang sesuai dengan pydantic di FastAPI
    bool success = await _reviewService.addReview(
      widget.product.id,
      _selectedRating,
      _commentCtrl.text, // Ini akan dikirim sebagai 'comment' ke backend
    );

    if (success) {
      _commentCtrl.clear();
      setState(() => _selectedRating = 5);
      _refreshReviews(); // Memperbarui daftar review secara otomatis
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Review submitted successfully!"),
          backgroundColor: primaryPurple,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      // Jika masih gagal, cek apakah IP laptop di review_service.dart sudah benar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to submit review. Check your backend/CORS."),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _addToCart() {
    Provider.of<CartProvider>(context, listen: false).addItem(widget.product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${widget.product.name} added to cart!"),
        backgroundColor: primaryPurple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // 1. Header dengan Gambar Produk
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            backgroundColor: primaryPurple,
            flexibleSpace: FlexibleSpaceBar(
              background: widget.product.image.isNotEmpty
                  ? Image.network(widget.product.image, fit: BoxFit.cover)
                  : Container(
                color: lightPurple.withOpacity(0.2),
                child: Icon(Icons.shopping_bag, size: 100, color: primaryPurple),
              ),
            ),
          ),

          // 2. Konten Detail & Review
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama & Harga
                  Text(
                    widget.product.name,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Rp ${widget.product.price.toStringAsFixed(0)}",
                    style: TextStyle(fontSize: 22, color: primaryPurple, fontWeight: FontWeight.w900),
                  ),
                  const Divider(height: 40),

                  // Deskripsi
                  const Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(widget.product.description, style: TextStyle(color: Colors.grey[600], height: 1.5)),

                  const SizedBox(height: 40),

                  // --- SECTION INPUT REVIEW ---
                  const Text("Write a Review", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        // Pilih Bintang
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            return IconButton(
                              onPressed: () => setState(() => _selectedRating = index + 1),
                              icon: Icon(
                                index < _selectedRating ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 32,
                              ),
                            );
                          }),
                        ),
                        TextField(
                          controller: _commentCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: "What do you think about this product?",
                            border: InputBorder.none,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _submitReview,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryPurple,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text("Post Review", style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // --- SECTION LIST REVIEW ---
                  const Text("Customer Reviews", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  FutureBuilder<List<Review>>(
                    future: _reviews,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Text("No reviews yet. Be the first!");
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final rev = snapshot.data![index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: lightPurple,
                                child: Text(rev.userName[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                              ),
                              title: Text(rev.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: List.generate(5, (i) => Icon(
                                        Icons.star, size: 14,
                                        color: i < rev.rating ? Colors.amber : Colors.grey[300]
                                    )),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(rev.comment),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 80), // Space for bottom button
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          onPressed: _addToCart,
          icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
          label: const Text("Add to Cart", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryPurple,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
    );
  }
}