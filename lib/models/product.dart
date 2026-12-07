
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double rating;
  final int ratingCount;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    required this.ratingCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingData = json['rating'];

    return Product(
      id: int.parse(
        (json['productId'] ?? json['id']).toString(),
      ),
      title: json['title'] ?? '',
      price: (json['price'] as num).toDouble(),
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      image: json['image'] ?? '',
      rating: ratingData is Map
          ? ((ratingData['rate'] ?? 0) as num).toDouble()
          : 0.0,
      ratingCount: ratingData is Map
          ? (ratingData['count'] ?? 0) as int
          : 0,
    );
  }
}
