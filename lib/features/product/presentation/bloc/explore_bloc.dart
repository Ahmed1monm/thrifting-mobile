import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_explore_products.dart';
import '../../domain/usecases/toggle_product_actions.dart';

// Events
abstract class ExploreEvent extends Equatable {
  const ExploreEvent();

  @override
  List<Object?> get props => [];
}

class LoadExploreProducts extends ExploreEvent {
  final bool refresh;

  const LoadExploreProducts({this.refresh = false});

  @override
  List<Object?> get props => [refresh];
}

class LoadMoreExploreProducts extends ExploreEvent {
  const LoadMoreExploreProducts();
}

class ToggleLike extends ExploreEvent {
  final String productId;

  const ToggleLike(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ToggleSave extends ExploreEvent {
  final String productId;

  const ToggleSave(this.productId);

  @override
  List<Object?> get props => [productId];
}

// States
abstract class ExploreState extends Equatable {
  const ExploreState();

  @override
  List<Object?> get props => [];
}

class ExploreInitial extends ExploreState {}

class ExploreLoading extends ExploreState {}

class ExploreLoaded extends ExploreState {
  final List<Product> products;
  final bool hasReachedMax;
  final int currentPage;
  final bool isLoadingMore;

  const ExploreLoaded({
    required this.products,
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.isLoadingMore = false,
  });

  ExploreLoaded copyWith({
    List<Product>? products,
    bool? hasReachedMax,
    int? currentPage,
    bool? isLoadingMore,
  }) {
    return ExploreLoaded(
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [products, hasReachedMax, currentPage, isLoadingMore];
}

class ExploreError extends ExploreState {
  final String message;

  const ExploreError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final GetExploreProducts getExploreProducts;
  final ToggleProductLike toggleProductLike;
  final ToggleProductSave toggleProductSave;

  static const int _pageLimit = 20;

  ExploreBloc({
    required this.getExploreProducts,
    required this.toggleProductLike,
    required this.toggleProductSave,
  }) : super(ExploreInitial()) {
    on<LoadExploreProducts>(_onLoadExploreProducts);
    on<LoadMoreExploreProducts>(_onLoadMoreExploreProducts);
    on<ToggleLike>(_onToggleLike);
    on<ToggleSave>(_onToggleSave);
  }

  Future<void> _onLoadExploreProducts(
    LoadExploreProducts event,
    Emitter<ExploreState> emit,
  ) async {
    if (!event.refresh) {
      emit(ExploreLoading());
    }

    final result = await getExploreProducts(
      const ExploreParams(page: 1, limit: _pageLimit),
    );

    result.fold(
      (failure) => emit(ExploreError(failure.message)),
      (products) => emit(ExploreLoaded(
        products: products,
        hasReachedMax: products.length < _pageLimit,
        currentPage: 1,
      )),
    );
  }

  Future<void> _onLoadMoreExploreProducts(
    LoadMoreExploreProducts event,
    Emitter<ExploreState> emit,
  ) async {
    if (state is! ExploreLoaded) return;

    final currentState = state as ExploreLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    final nextPage = currentState.currentPage + 1;
    final result = await getExploreProducts(
      ExploreParams(page: nextPage, limit: _pageLimit),
    );

    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (products) {
        if (products.isEmpty) {
          emit(currentState.copyWith(
            hasReachedMax: true,
            isLoadingMore: false,
          ));
        } else {
          emit(ExploreLoaded(
            products: [...currentState.products, ...products],
            hasReachedMax: products.length < _pageLimit,
            currentPage: nextPage,
            isLoadingMore: false,
          ));
        }
      },
    );
  }

  Future<void> _onToggleLike(
    ToggleLike event,
    Emitter<ExploreState> emit,
  ) async {
    if (state is! ExploreLoaded) return;

    final currentState = state as ExploreLoaded;
    final result = await toggleProductLike(event.productId);

    result.fold(
      (failure) => null,
      (updatedProduct) {
        final updatedProducts = currentState.products.map((p) {
          return p.id == event.productId ? updatedProduct : p;
        }).toList();

        emit(currentState.copyWith(products: updatedProducts));
      },
    );
  }

  Future<void> _onToggleSave(
    ToggleSave event,
    Emitter<ExploreState> emit,
  ) async {
    if (state is! ExploreLoaded) return;

    final currentState = state as ExploreLoaded;
    final result = await toggleProductSave(event.productId);

    result.fold(
      (failure) => null,
      (updatedProduct) {
        final updatedProducts = currentState.products.map((p) {
          return p.id == event.productId ? updatedProduct : p;
        }).toList();

        emit(currentState.copyWith(products: updatedProducts));
      },
    );
  }
}

