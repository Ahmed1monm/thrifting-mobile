import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

/// Implementation of ProductRepository
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Product>>> getExploreProducts({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final products = await remoteDataSource.getExploreProducts(
        page: page,
        limit: limit,
      );
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String productId) async {
    try {
      final product = await remoteDataSource.getProductById(productId);
      return Right(product);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getRelatedProducts({
    required String productId,
    int limit = 10,
  }) async {
    try {
      final products = await remoteDataSource.getRelatedProducts(
        productId: productId,
        limit: limit,
      );
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getSellerProducts({
    required String sellerId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final products = await remoteDataSource.getSellerProducts(
        sellerId: sellerId,
        page: page,
        limit: limit,
      );
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> toggleLike(String productId) async {
    try {
      final product = await remoteDataSource.toggleLike(productId);
      return Right(product);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> toggleSave(String productId) async {
    try {
      final product = await remoteDataSource.toggleSave(productId);
      return Right(product);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> addToCart(String productId) async {
    try {
      final result = await remoteDataSource.addToCart(productId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    String? category,
    double? minPrice,
    double? maxPrice,
    ProductCondition? condition,
    int page = 1,
    int limit = 20,
  }) async {
    // For now, use explore products as mock
    // Replace with actual search API later
    return getExploreProducts(page: page, limit: limit);
  }
}

