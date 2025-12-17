import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/product.dart';

/// Abstract repository for product operations
abstract class ProductRepository {
  /// Fetch products for explore/home feed
  /// [page] - Page number for pagination
  /// [limit] - Number of items per page
  Future<Either<Failure, List<Product>>> getExploreProducts({
    int page = 1,
    int limit = 20,
  });

  /// Fetch a single product by ID
  Future<Either<Failure, Product>> getProductById(String productId);

  /// Fetch related/similar products
  Future<Either<Failure, List<Product>>> getRelatedProducts({
    required String productId,
    int limit = 10,
  });

  /// Fetch products from a specific seller
  Future<Either<Failure, List<Product>>> getSellerProducts({
    required String sellerId,
    int page = 1,
    int limit = 20,
  });

  /// Like/unlike a product
  Future<Either<Failure, Product>> toggleLike(String productId);

  /// Save/unsave a product
  Future<Either<Failure, Product>> toggleSave(String productId);

  /// Add product to cart
  Future<Either<Failure, bool>> addToCart(String productId);

  /// Search products
  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    String? category,
    double? minPrice,
    double? maxPrice,
    ProductCondition? condition,
    int page = 1,
    int limit = 20,
  });
}

