import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case for toggling product like
class ToggleProductLike implements UseCase<Product, String> {
  final ProductRepository repository;

  ToggleProductLike(this.repository);

  @override
  Future<Either<Failure, Product>> call(String productId) {
    return repository.toggleLike(productId);
  }
}

/// Use case for toggling product save
class ToggleProductSave implements UseCase<Product, String> {
  final ProductRepository repository;

  ToggleProductSave(this.repository);

  @override
  Future<Either<Failure, Product>> call(String productId) {
    return repository.toggleSave(productId);
  }
}

/// Use case for adding product to cart
class AddProductToCart implements UseCase<bool, String> {
  final ProductRepository repository;

  AddProductToCart(this.repository);

  @override
  Future<Either<Failure, bool>> call(String productId) {
    return repository.addToCart(productId);
  }
}

