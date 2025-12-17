import 'package:get_it/get_it.dart';
import '../../features/product/data/datasources/product_remote_datasource.dart';
import '../../features/product/data/repositories/product_repository_impl.dart';
import '../../features/product/domain/repositories/product_repository.dart';
import '../../features/product/domain/usecases/get_explore_products.dart';
import '../../features/product/domain/usecases/get_related_products.dart';
import '../../features/product/domain/usecases/toggle_product_actions.dart';
import '../../features/product/presentation/bloc/explore_bloc.dart';
import '../../features/product/presentation/bloc/product_detail_bloc.dart';

// Chat feature
import '../../features/chat/data/datasources/chat_mock_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';

// Saved feature
import '../../features/saved/presentation/bloc/saved_bloc.dart';

// Cart feature
import '../../features/cart/presentation/bloc/cart_bloc.dart';

final sl = GetIt.instance;

/// Initialize all dependencies
Future<void> initDependencies() async {
  // ============= Data Sources (register first) =============
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductMockDataSource(),
  );
  sl.registerLazySingleton<ChatMockDataSource>(
    () => ChatMockDataSource(),
  );

  // ============= Repositories =============
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl<ProductRemoteDataSource>()),
  );
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(dataSource: sl<ChatMockDataSource>()),
  );

  // ============= Use Cases =============
  sl.registerLazySingleton<GetExploreProducts>(
    () => GetExploreProducts(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<GetRelatedProducts>(
    () => GetRelatedProducts(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<ToggleProductLike>(
    () => ToggleProductLike(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<ToggleProductSave>(
    () => ToggleProductSave(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<AddProductToCart>(
    () => AddProductToCart(sl<ProductRepository>()),
  );

  // ============= BLoCs =============
  sl.registerFactory<ExploreBloc>(
    () => ExploreBloc(
      getExploreProducts: sl<GetExploreProducts>(),
      toggleProductLike: sl<ToggleProductLike>(),
      toggleProductSave: sl<ToggleProductSave>(),
    ),
  );

  sl.registerFactory<ProductDetailBloc>(
    () => ProductDetailBloc(
      getRelatedProducts: sl<GetRelatedProducts>(),
      toggleProductLike: sl<ToggleProductLike>(),
      toggleProductSave: sl<ToggleProductSave>(),
      addProductToCart: sl<AddProductToCart>(),
    ),
  );

  // Chat, Saved, Cart BLoCs - Singletons to persist state
  sl.registerLazySingleton<ChatBloc>(
    () => ChatBloc(repository: sl<ChatRepository>()),
  );
  sl.registerLazySingleton<SavedBloc>(
    () => SavedBloc(),
  );
  sl.registerLazySingleton<CartBloc>(
    () => CartBloc(),
  );
}
