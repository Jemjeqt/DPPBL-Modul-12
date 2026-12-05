import '../config/api_config.dart';
import 'review.dart';

// Contoh JSON dari API:
// { "id": 20, "user_id": 37, "name": "Wortel", "description": "...",
//   "price": "10000.00", "stock": 59, "category": "Sayuran",
//   "image_url": "https://...", "private_image_url": null,
//   "pedagang": {"id": 37, "name": "...", "store_name": "..."},
//   "reviews": [ ... ] }

class Product {
  final int id;
  final int userId;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final String? externalImageUrl;
  final bool hasUploadedImage;
  final DateTime? updatedAt;
  final String storeName;
  final List<Review> reviews;

  Product({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.storeName,
    required this.hasUploadedImage,
    this.externalImageUrl,
    this.updatedAt,
    this.reviews = const [],
  });

  /// Gambar unggahan diambil dari GET /products/{id}/image,
  /// gambar bawaan seed memakai alamat luar.
  String? get imageUrl {
    if (hasUploadedImage) {
      return '${ApiConfig.baseUrl}/products/$id/image'
          '?v=${updatedAt?.millisecondsSinceEpoch}';
    }
    return externalImageUrl;
  }

  /// Rata-rata rating dari ulasan yang ikut dimuat (0 jika belum ada).
  double get averageRating {
    if (reviews.isEmpty) return 0;
    return reviews.fold<int>(0, (sum, r) => sum + r.rating) / reviews.length;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final pedagang = json['pedagang'];
    final storeName = pedagang is Map
        ? (pedagang['store_name'] ?? pedagang['name'] ?? '')
        : '';

    return Product(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0,
      stock: int.tryParse(json['stock'].toString()) ?? 0,
      category: json['category'] ?? '',
      storeName: storeName,
      hasUploadedImage: json['private_image_url'] != null,
      externalImageUrl: json['image_url'],
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
      reviews: json['reviews'] is List
          ? (json['reviews'] as List)
                .map((r) => Review.fromJson(r as Map<String, dynamic>))
                .toList()
          : const [],
    );
  }
}
