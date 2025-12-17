import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case for fetching related products
class GetRelatedProducts implements UseCase<List<Product>, RelatedParams> {
  final ProductRepository repository;

  GetRelatedProducts(this.repository);

  @override
  Future<Either<Failure, List<Product>>> call(RelatedParams params) {
    return repository.getRelatedProducts(
      productId: params.productId,
      limit: params.limit,
    );
  }
}

class RelatedParams {
  final String productId;
  final int limit;

  const RelatedParams({
    required this.productId,
    this.limit = 10,
  });
}

