import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../product/domain/entities/product.dart';

// Events
abstract class SavedEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadSavedProducts extends SavedEvent {}

class ToggleSavedProduct extends SavedEvent {
  final Product product;
  ToggleSavedProduct(this.product);

  @override
  List<Object?> get props => [product];
}

class RemoveSavedProduct extends SavedEvent {
  final String productId;
  RemoveSavedProduct(this.productId);

  @override
  List<Object?> get props => [productId];
}

// States
abstract class SavedState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SavedInitial extends SavedState {}

class SavedLoading extends SavedState {}

class SavedLoaded extends SavedState {
  final List<Product> products;

  SavedLoaded({required this.products});

  SavedLoaded copyWith({List<Product>? products}) {
    return SavedLoaded(products: products ?? this.products);
  }

  @override
  List<Object?> get props => [products];
}

class SavedError extends SavedState {
  final String message;
  SavedError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class SavedBloc extends Bloc<SavedEvent, SavedState> {
  final List<Product> _savedProducts = [];

  SavedBloc() : super(SavedInitial()) {
    on<LoadSavedProducts>(_onLoadSavedProducts);
    on<ToggleSavedProduct>(_onToggleSavedProduct);
    on<RemoveSavedProduct>(_onRemoveSavedProduct);
  }

  bool isProductSaved(String productId) {
    return _savedProducts.any((p) => p.id == productId);
  }

  int get savedCount => _savedProducts.length;

  Future<void> _onLoadSavedProducts(
    LoadSavedProducts event,
    Emitter<SavedState> emit,
  ) async {
    emit(SavedLoading());
    await Future.delayed(const Duration(milliseconds: 300));
    emit(SavedLoaded(products: List.from(_savedProducts)));
  }

  Future<void> _onToggleSavedProduct(
    ToggleSavedProduct event,
    Emitter<SavedState> emit,
  ) async {
    final existingIndex = _savedProducts.indexWhere((p) => p.id == event.product.id);

    if (existingIndex >= 0) {
      _savedProducts.removeAt(existingIndex);
    } else {
      _savedProducts.insert(0, event.product.copyWith(isSaved: true));
    }

    emit(SavedLoaded(products: List.from(_savedProducts)));
  }

  Future<void> _onRemoveSavedProduct(
    RemoveSavedProduct event,
    Emitter<SavedState> emit,
  ) async {
    _savedProducts.removeWhere((p) => p.id == event.productId);
    emit(SavedLoaded(products: List.from(_savedProducts)));
  }
}

