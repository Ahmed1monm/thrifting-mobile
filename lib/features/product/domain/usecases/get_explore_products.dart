import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case for fetching explore/home feed products
class GetExploreProducts implements UseCase<List<Product>, ExploreParams> {
  final ProductRepository repository;

  GetExploreProducts(this.repository);

  @override
  Future<Either<Failure, List<Product>>> call(ExploreParams params) {
    return repository.getExploreProducts(
      page: params.page,
      limit: params.limit,
    );
  }
}

class ExploreParams {
  final int page;
  final int limit;

  const ExploreParams({
    this.page = 1,
    this.limit = 20,
  });
}

