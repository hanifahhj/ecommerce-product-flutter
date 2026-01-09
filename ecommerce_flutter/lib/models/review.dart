class Review {
  final String id;
  final int productId;
  final String userName;
  final int rating;
  final String comment;

  Review({
    required this.id,
    required this.productId,
    required this.userName,
    required this.rating,
    required this.comment,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['_id'] ?? '',
      productId: json['product_id'] is int
          ? json['product_id']
          : int.parse(json['product_id'].toString()),
      userName: json['user_name'] ?? 'Anonymous',
      rating: json['rating'] is int
          ? json['rating']
          : int.parse(json['rating'].toString()),
      comment: json['comment'] ?? '',
    );
  }
}