import '../../domain/entities/product.dart';

/// Product model for data layer - handles JSON serialization
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.media,
    required super.price,
    super.originalPrice,
    super.currency,
    required super.condition,
    required super.category,
    required super.tags,
    required super.size,
    required super.brand,
    required super.seller,
    required super.createdAt,
    super.likesCount,
    super.commentsCount,
    super.savesCount,
    super.isLiked,
    super.isSaved,
    super.hasShipping,
    super.shippingCost,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      media: (json['media'] as List<dynamic>)
          .map((m) => ProductMediaModel.fromJson(m as Map<String, dynamic>))
          .toList(),
      price: (json['price'] as num).toDouble(),
      originalPrice: json['original_price'] != null
          ? (json['original_price'] as num).toDouble()
          : null,
      currency: json['currency'] as String? ?? 'USD',
      condition: ProductCondition.values.firstWhere(
        (c) => c.name == json['condition'],
        orElse: () => ProductCondition.good,
      ),
      category: json['category'] as String,
      tags: List<String>.from(json['tags'] as List<dynamic>),
      size: json['size'] as String,
      brand: json['brand'] as String,
      seller: SellerModel.fromJson(json['seller'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['created_at'] as String),
      likesCount: json['likes_count'] as int? ?? 0,
      commentsCount: json['comments_count'] as int? ?? 0,
      savesCount: json['saves_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
      isSaved: json['is_saved'] as bool? ?? false,
      hasShipping: json['has_shipping'] as bool? ?? false,
      shippingCost: json['shipping_cost'] != null
          ? (json['shipping_cost'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'media': media.map((m) => (m as ProductMediaModel).toJson()).toList(),
      'price': price,
      'original_price': originalPrice,
      'currency': currency,
      'condition': condition.name,
      'category': category,
      'tags': tags,
      'size': size,
      'brand': brand,
      'seller': (seller as SellerModel).toJson(),
      'created_at': createdAt.toIso8601String(),
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'saves_count': savesCount,
      'is_liked': isLiked,
      'is_saved': isSaved,
      'has_shipping': hasShipping,
      'shipping_cost': shippingCost,
    };
  }

  /// Convert entity to model
  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      title: product.title,
      description: product.description,
      media: product.media,
      price: product.price,
      originalPrice: product.originalPrice,
      currency: product.currency,
      condition: product.condition,
      category: product.category,
      tags: product.tags,
      size: product.size,
      brand: product.brand,
      seller: product.seller,
      createdAt: product.createdAt,
      likesCount: product.likesCount,
      commentsCount: product.commentsCount,
      savesCount: product.savesCount,
      isLiked: product.isLiked,
      isSaved: product.isSaved,
      hasShipping: product.hasShipping,
      shippingCost: product.shippingCost,
    );
  }
}

/// Product media model
class ProductMediaModel extends ProductMedia {
  const ProductMediaModel({
    required super.id,
    required super.url,
    required super.type,
    super.thumbnailUrl,
    super.durationMs,
  });

  factory ProductMediaModel.fromJson(Map<String, dynamic> json) {
    return ProductMediaModel(
      id: json['id'] as String,
      url: json['url'] as String,
      type: MediaType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => MediaType.image,
      ),
      thumbnailUrl: json['thumbnail_url'] as String?,
      durationMs: json['duration_ms'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'type': type.name,
      'thumbnail_url': thumbnailUrl,
      'duration_ms': durationMs,
    };
  }
}

/// Seller model
class SellerModel extends Seller {
  const SellerModel({
    required super.id,
    required super.username,
    required super.displayName,
    required super.avatarUrl,
    super.isVerified,
    super.totalSales,
    super.rating,
  });

  factory SellerModel.fromJson(Map<String, dynamic> json) {
    return SellerModel(
      id: json['id'] as String,
      username: json['username'] as String,
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String,
      isVerified: json['is_verified'] as bool? ?? false,
      totalSales: json['total_sales'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'is_verified': isVerified,
      'total_sales': totalSales,
      'rating': rating,
    };
  }
}

