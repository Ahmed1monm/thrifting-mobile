import 'package:equatable/equatable.dart';

/// Represents a media item (image or video) in a product post
class ProductMedia extends Equatable {
  final String id;
  final String url;
  final MediaType type;
  final String? thumbnailUrl;
  final int? durationMs; // For videos

  const ProductMedia({
    required this.id,
    required this.url,
    required this.type,
    this.thumbnailUrl,
    this.durationMs,
  });

  bool get isVideo => type == MediaType.video;
  bool get isImage => type == MediaType.image;

  @override
  List<Object?> get props => [id, url, type, thumbnailUrl, durationMs];
}

enum MediaType { image, video }

/// Product condition enum
enum ProductCondition {
  newWithTags('New with tags'),
  likeNew('Like New'),
  good('Good'),
  fair('Fair');

  final String label;
  const ProductCondition(this.label);
}

/// Seller/Owner information
class Seller extends Equatable {
  final String id;
  final String username;
  final String displayName;
  final String avatarUrl;
  final bool isVerified;
  final int totalSales;
  final double rating;

  const Seller({
    required this.id,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    this.isVerified = false,
    this.totalSales = 0,
    this.rating = 0.0,
  });

  @override
  List<Object?> get props =>
      [id, username, displayName, avatarUrl, isVerified, totalSales, rating];
}

/// Main Product entity
class Product extends Equatable {
  final String id;
  final String title;
  final String description;
  final List<ProductMedia> media;
  final double price;
  final double? originalPrice;
  final String currency;
  final ProductCondition condition;
  final String category;
  final List<String> tags;
  final String size;
  final String brand;
  final Seller seller;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final int savesCount;
  final bool isLiked;
  final bool isSaved;
  final bool hasShipping;
  final double? shippingCost;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.media,
    required this.price,
    this.originalPrice,
    this.currency = 'USD',
    required this.condition,
    required this.category,
    required this.tags,
    required this.size,
    required this.brand,
    required this.seller,
    required this.createdAt,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.savesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.hasShipping = false,
    this.shippingCost,
  });

  /// Calculate discount percentage
  int? get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return null;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  /// Check if product has discount
  bool get hasDiscount => discountPercentage != null && discountPercentage! > 0;

  /// Check if product has free shipping
  bool get hasFreeShipping => hasShipping && (shippingCost == null || shippingCost == 0);

  /// Get primary media (first image/video)
  ProductMedia get primaryMedia => media.first;

  /// Get media count
  int get mediaCount => media.length;

  /// Check if product has multiple media
  bool get hasMultipleMedia => media.length > 1;

  /// Copy with method for updating product state
  Product copyWith({
    String? id,
    String? title,
    String? description,
    List<ProductMedia>? media,
    double? price,
    double? originalPrice,
    String? currency,
    ProductCondition? condition,
    String? category,
    List<String>? tags,
    String? size,
    String? brand,
    Seller? seller,
    DateTime? createdAt,
    int? likesCount,
    int? commentsCount,
    int? savesCount,
    bool? isLiked,
    bool? isSaved,
    bool? hasShipping,
    double? shippingCost,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      media: media ?? this.media,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      currency: currency ?? this.currency,
      condition: condition ?? this.condition,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      size: size ?? this.size,
      brand: brand ?? this.brand,
      seller: seller ?? this.seller,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      savesCount: savesCount ?? this.savesCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      hasShipping: hasShipping ?? this.hasShipping,
      shippingCost: shippingCost ?? this.shippingCost,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        media,
        price,
        originalPrice,
        currency,
        condition,
        category,
        tags,
        size,
        brand,
        seller,
        createdAt,
        likesCount,
        commentsCount,
        savesCount,
        isLiked,
        isSaved,
        hasShipping,
        shippingCost,
      ];
}

