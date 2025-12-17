import '../models/product_model.dart';
import 'product_mock_data.dart';

/// Abstract interface for product data source
abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getExploreProducts({
    int page = 1,
    int limit = 20,
  });

  Future<ProductModel> getProductById(String productId);

  Future<List<ProductModel>> getRelatedProducts({
    required String productId,
    int limit = 10,
  });

  Future<List<ProductModel>> getSellerProducts({
    required String sellerId,
    int page = 1,
    int limit = 20,
  });

  Future<ProductModel> toggleLike(String productId);

  Future<ProductModel> toggleSave(String productId);

  Future<bool> addToCart(String productId);
}

/// Mock implementation of ProductRemoteDataSource
/// Replace with actual API calls later
class ProductMockDataSource implements ProductRemoteDataSource {
  // Simulated in-memory state for likes and saves
  final Map<String, bool> _likedProducts = {};
  final Map<String, bool> _savedProducts = {};

  ProductMockDataSource() {
    // Initialize with mock data state
    for (final product in ProductMockData.products) {
      _likedProducts[product['id'] as String] = product['is_liked'] as bool? ?? false;
      _savedProducts[product['id'] as String] = product['is_saved'] as bool? ?? false;
    }
  }

  @override
  Future<List<ProductModel>> getExploreProducts({
    int page = 1,
    int limit = 20,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final startIndex = (page - 1) * limit;
    final endIndex = startIndex + limit;

    if (startIndex >= ProductMockData.products.length) {
      return [];
    }

    final products = ProductMockData.products
        .sublist(
          startIndex,
          endIndex > ProductMockData.products.length
              ? ProductMockData.products.length
              : endIndex,
        )
        .map((json) => _enrichWithLocalState(ProductModel.fromJson(json)))
        .toList();

    return products;
  }

  @override
  Future<ProductModel> getProductById(String productId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final productJson = ProductMockData.products.firstWhere(
      (p) => p['id'] == productId,
      orElse: () => throw Exception('Product not found'),
    );

    return _enrichWithLocalState(ProductModel.fromJson(productJson));
  }

  @override
  Future<List<ProductModel>> getRelatedProducts({
    required String productId,
    int limit = 10,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    // Get current product to find related items
    final currentProduct = ProductMockData.products.firstWhere(
      (p) => p['id'] == productId,
      orElse: () => ProductMockData.products.first,
    );

    // Filter products in same category, excluding current product
    final relatedProducts = ProductMockData.products
        .where((p) =>
            p['id'] != productId &&
            (p['category'] == currentProduct['category'] ||
                (p['tags'] as List).any(
                    (tag) => (currentProduct['tags'] as List).contains(tag))))
        .take(limit)
        .map((json) => _enrichWithLocalState(ProductModel.fromJson(json)))
        .toList();

    // If not enough related products, fill with random products
    if (relatedProducts.length < limit) {
      final remaining = ProductMockData.products
          .where((p) =>
              p['id'] != productId &&
              !relatedProducts.any((rp) => rp.id == p['id']))
          .take(limit - relatedProducts.length)
          .map((json) => _enrichWithLocalState(ProductModel.fromJson(json)));
      relatedProducts.addAll(remaining);
    }

    return relatedProducts;
  }

  @override
  Future<List<ProductModel>> getSellerProducts({
    required String sellerId,
    int page = 1,
    int limit = 20,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final sellerProducts = ProductMockData.products
        .where((p) => (p['seller'] as Map)['id'] == sellerId)
        .skip((page - 1) * limit)
        .take(limit)
        .map((json) => _enrichWithLocalState(ProductModel.fromJson(json)))
        .toList();

    return sellerProducts;
  }

  @override
  Future<ProductModel> toggleLike(String productId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    _likedProducts[productId] = !(_likedProducts[productId] ?? false);

    final productJson = ProductMockData.products.firstWhere(
      (p) => p['id'] == productId,
      orElse: () => throw Exception('Product not found'),
    );

    var product = ProductModel.fromJson(productJson);
    final isLiked = _likedProducts[productId] ?? false;

    product = ProductModel(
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
      likesCount: isLiked ? product.likesCount + 1 : product.likesCount - 1,
      commentsCount: product.commentsCount,
      savesCount: product.savesCount,
      isLiked: isLiked,
      isSaved: _savedProducts[productId] ?? product.isSaved,
      hasShipping: product.hasShipping,
      shippingCost: product.shippingCost,
    );

    return product;
  }

  @override
  Future<ProductModel> toggleSave(String productId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    _savedProducts[productId] = !(_savedProducts[productId] ?? false);

    final productJson = ProductMockData.products.firstWhere(
      (p) => p['id'] == productId,
      orElse: () => throw Exception('Product not found'),
    );

    var product = ProductModel.fromJson(productJson);
    final isSaved = _savedProducts[productId] ?? false;

    product = ProductModel(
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
      savesCount: isSaved ? product.savesCount + 1 : product.savesCount - 1,
      isLiked: _likedProducts[productId] ?? product.isLiked,
      isSaved: isSaved,
      hasShipping: product.hasShipping,
      shippingCost: product.shippingCost,
    );

    return product;
  }

  @override
  Future<bool> addToCart(String productId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Simulate successful cart addition
    return true;
  }

  /// Helper to enrich product with local like/save state
  ProductModel _enrichWithLocalState(ProductModel product) {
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
      isLiked: _likedProducts[product.id] ?? product.isLiked,
      isSaved: _savedProducts[product.id] ?? product.isSaved,
      hasShipping: product.hasShipping,
      shippingCost: product.shippingCost,
    );
  }
}

