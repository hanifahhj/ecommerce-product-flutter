class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String image; // <--- 1. TAMBAH FIELD INI

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.image = "", // Default kosong jika tidak ada gambar
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? "Tanpa Nama",
      description: json['description'] ?? "Tidak ada deskripsi",
      // Pastikan konversi ke double aman
      price: json['price'] is int
          ? (json['price'] as int).toDouble()
          : (json['price'] ?? 0.0),
      image: json['image'] ?? "", // <--- 2. AMBIL DARI JSON
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "description": description,
      "price": price,
      "image": image, // <--- 3. KIRIM KE JSON
    };
  }
}