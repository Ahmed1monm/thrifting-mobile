import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../product/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';

// Events
abstract class CartEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadCart extends CartEvent {}

class AddToCart extends CartEvent {
  final Product product;
  AddToCart(this.product);

  @override
  List<Object?> get props => [product];
}

class RemoveFromCart extends CartEvent {
  final String cartItemId;
  RemoveFromCart(this.cartItemId);

  @override
  List<Object?> get props => [cartItemId];
}

class UpdateCartQuantity extends CartEvent {
  final String cartItemId;
  final int quantity;
  UpdateCartQuantity({required this.cartItemId, required this.quantity});

  @override
  List<Object?> get props => [cartItemId, quantity];
}

class ClearCart extends CartEvent {}

// States
abstract class CartState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItem> items;
  final bool addedToCart;

  CartLoaded({required this.items, this.addedToCart = false});

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  double get shipping => subtotal > 100 ? 0 : 9.99;
  double get total => subtotal + shipping;
  int get itemCount => items.length;

  CartLoaded copyWith({List<CartItem>? items, bool? addedToCart}) {
    return CartLoaded(
      items: items ?? this.items,
      addedToCart: addedToCart ?? false,
    );
  }

  @override
  List<Object?> get props => [items, addedToCart];
}

class CartError extends CartState {
  final String message;
  CartError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class CartBloc extends Bloc<CartEvent, CartState> {
  final List<CartItem> _cartItems = [];

  CartBloc() : super(CartInitial()) {
    on<LoadCart>(_onLoadCart);
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<UpdateCartQuantity>(_onUpdateQuantity);
    on<ClearCart>(_onClearCart);
  }

  int get itemCount => _cartItems.length;

  bool isInCart(String productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  Future<void> _onLoadCart(LoadCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    await Future.delayed(const Duration(milliseconds: 300));
    emit(CartLoaded(items: List.from(_cartItems)));
  }

  Future<void> _onAddToCart(AddToCart event, Emitter<CartState> emit) async {
    // Check if product already in cart
    final existingIndex = _cartItems.indexWhere(
      (item) => item.product.id == event.product.id,
    );

    if (existingIndex >= 0) {
      // Update quantity
      final existing = _cartItems[existingIndex];
      _cartItems[existingIndex] = existing.copyWith(
        quantity: existing.quantity + 1,
      );
    } else {
      // Add new item
      _cartItems.add(CartItem(
        id: 'cart_${DateTime.now().millisecondsSinceEpoch}',
        product: event.product,
        addedAt: DateTime.now(),
      ));
    }

    emit(CartLoaded(items: List.from(_cartItems), addedToCart: true));
  }

  Future<void> _onRemoveFromCart(
    RemoveFromCart event,
    Emitter<CartState> emit,
  ) async {
    _cartItems.removeWhere((item) => item.id == event.cartItemId);
    emit(CartLoaded(items: List.from(_cartItems)));
  }

  Future<void> _onUpdateQuantity(
    UpdateCartQuantity event,
    Emitter<CartState> emit,
  ) async {
    if (event.quantity <= 0) {
      _cartItems.removeWhere((item) => item.id == event.cartItemId);
    } else {
      final index = _cartItems.indexWhere((item) => item.id == event.cartItemId);
      if (index >= 0) {
        _cartItems[index] = _cartItems[index].copyWith(quantity: event.quantity);
      }
    }

    emit(CartLoaded(items: List.from(_cartItems)));
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    _cartItems.clear();
    emit(CartLoaded(items: []));
  }
}

