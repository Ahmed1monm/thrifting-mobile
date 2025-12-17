import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_related_products.dart';
import '../../domain/usecases/toggle_product_actions.dart';

// Events
abstract class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductDetail extends ProductDetailEvent {
  final Product product;

  const LoadProductDetail(this.product);

  @override
  List<Object?> get props => [product];
}

class LoadRelatedProducts extends ProductDetailEvent {
  final String productId;

  const LoadRelatedProducts(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ToggleProductLikeEvent extends ProductDetailEvent {
  final String productId;

  const ToggleProductLikeEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ToggleProductSaveEvent extends ProductDetailEvent {
  final String productId;

  const ToggleProductSaveEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class AddToCartEvent extends ProductDetailEvent {
  final String productId;

  const AddToCartEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

// States
abstract class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

class ProductDetailInitial extends ProductDetailState {}

class ProductDetailLoading extends ProductDetailState {}

class ProductDetailLoaded extends ProductDetailState {
  final Product product;
  final List<Product> relatedProducts;
  final bool isLoadingRelated;
  final bool? addToCartSuccess;

  const ProductDetailLoaded({
    required this.product,
    this.relatedProducts = const [],
    this.isLoadingRelated = false,
    this.addToCartSuccess,
  });

  ProductDetailLoaded copyWith({
    Product? product,
    List<Product>? relatedProducts,
    bool? isLoadingRelated,
    bool? addToCartSuccess,
  }) {
    return ProductDetailLoaded(
      product: product ?? this.product,
      relatedProducts: relatedProducts ?? this.relatedProducts,
      isLoadingRelated: isLoadingRelated ?? this.isLoadingRelated,
      addToCartSuccess: addToCartSuccess,
    );
  }

  @override
  List<Object?> get props =>
      [product, relatedProducts, isLoadingRelated, addToCartSuccess];
}

class ProductDetailError extends ProductDetailState {
  final String message;

  const ProductDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetRelatedProducts getRelatedProducts;
  final ToggleProductLike toggleProductLike;
  final ToggleProductSave toggleProductSave;
  final AddProductToCart addProductToCart;

  ProductDetailBloc({
    required this.getRelatedProducts,
    required this.toggleProductLike,
    required this.toggleProductSave,
    required this.addProductToCart,
  }) : super(ProductDetailInitial()) {
    on<LoadProductDetail>(_onLoadProductDetail);
    on<LoadRelatedProducts>(_onLoadRelatedProducts);
    on<ToggleProductLikeEvent>(_onToggleLike);
    on<ToggleProductSaveEvent>(_onToggleSave);
    on<AddToCartEvent>(_onAddToCart);
  }

  void _onLoadProductDetail(
    LoadProductDetail event,
    Emitter<ProductDetailState> emit,
  ) {
    emit(ProductDetailLoaded(
      product: event.product,
      isLoadingRelated: true,
    ));

    add(LoadRelatedProducts(event.product.id));
  }

  Future<void> _onLoadRelatedProducts(
    LoadRelatedProducts event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    emit(currentState.copyWith(isLoadingRelated: true));

    final result = await getRelatedProducts(
      RelatedParams(productId: event.productId, limit: 10),
    );

    result.fold(
      (failure) => emit(currentState.copyWith(
        isLoadingRelated: false,
        relatedProducts: [],
      )),
      (products) => emit(currentState.copyWith(
        relatedProducts: products,
        isLoadingRelated: false,
      )),
    );
  }

  Future<void> _onToggleLike(
    ToggleProductLikeEvent event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    final result = await toggleProductLike(event.productId);

    result.fold(
      (failure) => null,
      (updatedProduct) {
        if (currentState.product.id == event.productId) {
          emit(currentState.copyWith(product: updatedProduct));
        } else {
          // Update in related products
          final updatedRelated = currentState.relatedProducts.map((p) {
            return p.id == event.productId ? updatedProduct : p;
          }).toList();
          emit(currentState.copyWith(relatedProducts: updatedRelated));
        }
      },
    );
  }

  Future<void> _onToggleSave(
    ToggleProductSaveEvent event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    final result = await toggleProductSave(event.productId);

    result.fold(
      (failure) => null,
      (updatedProduct) {
        if (currentState.product.id == event.productId) {
          emit(currentState.copyWith(product: updatedProduct));
        } else {
          final updatedRelated = currentState.relatedProducts.map((p) {
            return p.id == event.productId ? updatedProduct : p;
          }).toList();
          emit(currentState.copyWith(relatedProducts: updatedRelated));
        }
      },
    );
  }

  Future<void> _onAddToCart(
    AddToCartEvent event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    final result = await addProductToCart(event.productId);

    result.fold(
      (failure) => emit(currentState.copyWith(addToCartSuccess: false)),
      (success) => emit(currentState.copyWith(addToCartSuccess: success)),
    );
  }
}

