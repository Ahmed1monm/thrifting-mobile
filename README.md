# Thriftly 🛍️

A social thrifting mobile application built with Flutter. Discover sustainable fashion, connect with sellers, and find unique second-hand treasures.

## ✨ Features

- **Instagram Explore-style Home**: Staggered masonry grid with auto-loading, double-tap to like, and pull-to-refresh
- **Pinterest-inspired Product View**: 65% media viewer + 35% related products layout
- **Fullscreen Media Viewer**: Pinch-to-zoom, swipe navigation, thumbnail strip
- **Product Actions**: Like, save, share, add to cart, buy now, message seller
- **Social Engagement**: Likes, comments, saves counters, seller verification badges
- **Real-time Chat**: Messenger-style chat with read receipts, product sharing, and online status
- **Saved Products**: Save and organize your favorite items
- **Shopping Cart**: Add products, update quantities, checkout flow
- **Bottom Navigation**: Home, Chats, Saved, Cart with badge counts

## 📁 Project Structure

```
lib/
├── core/                              # Shared/Core functionality
│   ├── constants/
│   │   ├── app_colors.dart           # Color palette (Terracotta, Sage, Gold)
│   │   ├── app_spacing.dart          # Spacing system & border radius
│   │   └── app_strings.dart          # Localization-ready strings
│   ├── theme/
│   │   └── app_theme.dart            # Light/Dark theme configuration
│   ├── utils/
│   │   └── extensions.dart           # Context, String, Num extensions
│   ├── widgets/                       # Reusable widgets
│   │   ├── cached_image.dart         # Network image with caching
│   │   ├── action_button.dart        # Action buttons (circle, labeled)
│   │   ├── price_tag.dart            # Price display with discount
│   │   └── seller_avatar.dart        # Seller info components
│   ├── error/
│   │   └── failures.dart             # Failure types for error handling
│   ├── usecases/
│   │   └── usecase.dart              # Base UseCase interface
│   └── di/
│       └── injection_container.dart  # GetIt dependency injection
│
├── features/                          # Feature modules
│   ├── shell/                         # App Shell with Bottom Navigation
│   │   └── presentation/
│   │       └── pages/
│   │           └── main_shell.dart   # Main shell with bottom nav
│   │
│   ├── product/                       # Product Feature
│   │   ├── data/                      # Data Layer
│   │   │   ├── datasources/
│   │   │   │   ├── product_mock_data.dart       # Mock JSON (16+ products with videos)
│   │   │   │   └── product_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── product_model.dart
│   │   │   └── repositories/
│   │   │       └── product_repository_impl.dart
│   │   │
│   │   ├── domain/                    # Domain Layer
│   │   │   ├── entities/
│   │   │   │   └── product.dart      # Product, Seller, Media entities
│   │   │   ├── repositories/
│   │   │   │   └── product_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_explore_products.dart
│   │   │       ├── get_related_products.dart
│   │   │       └── toggle_product_actions.dart
│   │   │
│   │   └── presentation/              # Presentation Layer
│   │       ├── bloc/
│   │       │   ├── explore_bloc.dart
│   │       │   └── product_detail_bloc.dart
│   │       ├── pages/
│   │       │   ├── home_page.dart              # Instagram Explore grid
│   │       │   ├── product_detail_page.dart    # Pinterest-style detail
│   │       │   └── fullscreen_media_viewer.dart
│   │       └── widgets/
│   │           ├── explore_grid.dart
│   │           ├── product_grid_item.dart
│   │           ├── product_media_viewer.dart
│   │           ├── product_action_overlay.dart
│   │           └── related_products_grid.dart
│   │
│   ├── chat/                          # Chat Feature (Messenger-style)
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── chat_mock_datasource.dart    # Mock chats & messages
│   │   │   ├── models/
│   │   │   │   └── chat_model.dart
│   │   │   └── repositories/
│   │   │       └── chat_repository_impl.dart
│   │   │
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── chat.dart         # Chat, Message, ProductPreview
│   │   │   └── repositories/
│   │   │       └── chat_repository.dart
│   │   │
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   └── chat_bloc.dart
│   │       ├── pages/
│   │       │   ├── chats_list_page.dart        # Chat list with online status
│   │       │   └── chat_conversation_page.dart  # Messages with read receipts
│   │       └── widgets/
│   │           ├── message_bubble.dart          # Text/product message bubbles
│   │           └── product_preview_card.dart    # Shared product card
│   │
│   ├── saved/                         # Saved Products Feature
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   └── saved_bloc.dart
│   │       └── pages/
│   │           └── saved_page.dart
│   │
│   └── cart/                          # Shopping Cart Feature
│       ├── domain/
│       │   └── entities/
│       │       └── cart_item.dart
│       └── presentation/
│           ├── bloc/
│           │   └── cart_bloc.dart
│           └── pages/
│               └── cart_page.dart
│
└── main.dart                          # App entry point with BLoC providers
```

## 🚀 How to Run

### Prerequisites

- Flutter SDK (3.10.4 or higher)
- Dart SDK (3.10.4 or higher)
- Android Studio / VS Code with Flutter extensions
- Android Emulator or iOS Simulator (or physical device)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd thrifting
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # Run in debug mode
   flutter run

   # Run on specific device
   flutter run -d <device_id>

   # Run in release mode
   flutter run --release
   ```

4. **Build for production**
   ```bash
   # Android APK
   flutter build apk --release

   # Android App Bundle
   flutter build appbundle --release

   # iOS
   flutter build ios --release
   ```

## 🔧 How to Implement a New Feature

This project follows **Clean Architecture** with three layers: Data, Domain, and Presentation.

### Step 1: Define the Entity (Domain Layer)

Create your entity in `lib/features/<feature>/domain/entities/`:

```dart
// lib/features/wishlist/domain/entities/wishlist_item.dart
import 'package:equatable/equatable.dart';

class WishlistItem extends Equatable {
  final String id;
  final String productId;
  final DateTime addedAt;

  const WishlistItem({
    required this.id,
    required this.productId,
    required this.addedAt,
  });

  @override
  List<Object?> get props => [id, productId, addedAt];
}
```

### Step 2: Create Repository Interface (Domain Layer)

Define the contract in `lib/features/<feature>/domain/repositories/`:

```dart
// lib/features/wishlist/domain/repositories/wishlist_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/wishlist_item.dart';

abstract class WishlistRepository {
  Future<Either<Failure, List<WishlistItem>>> getWishlistItems();
  Future<Either<Failure, WishlistItem>> addToWishlist(String productId);
  Future<Either<Failure, bool>> removeFromWishlist(String itemId);
}
```

### Step 3: Create Use Cases (Domain Layer)

One use case per action in `lib/features/<feature>/domain/usecases/`:

```dart
// lib/features/wishlist/domain/usecases/add_to_wishlist.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/wishlist_item.dart';
import '../repositories/wishlist_repository.dart';

class AddToWishlist {
  final WishlistRepository repository;

  AddToWishlist(this.repository);

  Future<Either<Failure, WishlistItem>> call(String productId) {
    return repository.addToWishlist(productId);
  }
}
```

### Step 4: Create Model (Data Layer)

Add JSON serialization in `lib/features/<feature>/data/models/`:

```dart
// lib/features/wishlist/data/models/wishlist_item_model.dart
import '../../domain/entities/wishlist_item.dart';

class WishlistItemModel extends WishlistItem {
  const WishlistItemModel({
    required super.id,
    required super.productId,
    required super.addedAt,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      addedAt: DateTime.parse(json['added_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'added_at': addedAt.toIso8601String(),
    };
  }
}
```

### Step 5: Create Data Source (Data Layer)

Implement API calls in `lib/features/<feature>/data/datasources/`:

```dart
// lib/features/wishlist/data/datasources/wishlist_datasource.dart
import '../models/wishlist_item_model.dart';

abstract class WishlistDataSource {
  Future<List<WishlistItemModel>> getWishlistItems();
  Future<WishlistItemModel> addToWishlist(String productId);
  Future<bool> removeFromWishlist(String itemId);
}

// Mock implementation (replace with real API later)
class WishlistMockDataSource implements WishlistDataSource {
  final List<WishlistItemModel> _items = [];

  @override
  Future<List<WishlistItemModel>> getWishlistItems() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _items;
  }

  @override
  Future<WishlistItemModel> addToWishlist(String productId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final item = WishlistItemModel(
      id: 'wishlist_${DateTime.now().millisecondsSinceEpoch}',
      productId: productId,
      addedAt: DateTime.now(),
    );
    _items.add(item);
    return item;
  }

  @override
  Future<bool> removeFromWishlist(String itemId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _items.removeWhere((item) => item.id == itemId);
    return true;
  }
}
```

### Step 6: Implement Repository (Data Layer)

Connect data source to domain in `lib/features/<feature>/data/repositories/`:

```dart
// lib/features/wishlist/data/repositories/wishlist_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/wishlist_item.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/wishlist_datasource.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  final WishlistDataSource dataSource;

  WishlistRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, List<WishlistItem>>> getWishlistItems() async {
    try {
      final items = await dataSource.getWishlistItems();
      return Right(items);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ... other methods
}
```

### Step 7: Create BLoC (Presentation Layer)

State management in `lib/features/<feature>/presentation/bloc/`:

```dart
// lib/features/wishlist/presentation/bloc/wishlist_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/wishlist_item.dart';
import '../../domain/usecases/add_to_wishlist.dart';

// Events
abstract class WishlistEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddItemToWishlist extends WishlistEvent {
  final String productId;
  AddItemToWishlist(this.productId);

  @override
  List<Object?> get props => [productId];
}

// States
abstract class WishlistState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WishlistInitial extends WishlistState {}
class WishlistLoading extends WishlistState {}
class WishlistLoaded extends WishlistState {
  final List<WishlistItem> items;
  WishlistLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

// BLoC
class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final AddToWishlist addToWishlist;

  WishlistBloc({required this.addToWishlist}) : super(WishlistInitial()) {
    on<AddItemToWishlist>(_onAddItemToWishlist);
  }

  Future<void> _onAddItemToWishlist(
    AddItemToWishlist event,
    Emitter<WishlistState> emit,
  ) async {
    emit(WishlistLoading());
    final result = await addToWishlist(event.productId);
    result.fold(
      (failure) => emit(WishlistInitial()),
      (item) => emit(WishlistLoaded([item])),
    );
  }
}
```

### Step 8: Register Dependencies

Add to `lib/core/di/injection_container.dart`:

```dart
// BLoC
sl.registerFactory(() => WishlistBloc(addToWishlist: sl()));

// Use Cases
sl.registerLazySingleton(() => AddToWishlist(sl()));

// Repository
sl.registerLazySingleton<WishlistRepository>(
  () => WishlistRepositoryImpl(dataSource: sl()),
);

// Data Source
sl.registerLazySingleton<WishlistDataSource>(
  () => WishlistMockDataSource(),
);
```

### Step 9: Create UI (Presentation Layer)

Build pages/widgets in `lib/features/<feature>/presentation/pages/` and `widgets/`.

## 🎨 Design System

### Colors
| Name | Hex | Usage |
|------|-----|-------|
| Primary | `#CB6040` | Buttons, links, accents |
| Secondary | `#8FA68E` | Tags, badges |
| Accent | `#D4A574` | Highlights, ratings |
| Background | `#FCFBF9` | Page backgrounds |
| Surface | `#FFFFFF` | Cards, sheets |
| Like | `#E74C3C` | Heart icons |
| Save | `#3498DB` | Bookmark icons |
| Success | `#2ECC71` | Success states |

### Spacing
- `xs`: 4px | `sm`: 8px | `md`: 12px | `lg`: 16px | `xl`: 20px | `xxl`: 24px

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management |
| `get_it` | Dependency injection |
| `dartz` | Functional programming (Either) |
| `equatable` | Value equality |
| `cached_network_image` | Image caching |
| `flutter_staggered_grid_view` | Masonry grid |
| `photo_view` | Pinch-to-zoom |
| `shimmer` | Loading placeholders |
| `intl` | Number/date formatting |

## 🔌 Connecting to Real API

Replace mock data sources with real API implementations:

```dart
// lib/features/product/data/datasources/product_api_datasource.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductApiDataSource implements ProductRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  ProductApiDataSource({required this.client, required this.baseUrl});

  @override
  Future<List<ProductModel>> getExploreProducts({int page = 1, int limit = 20}) async {
    final response = await client.get(
      Uri.parse('$baseUrl/products?page=$page&limit=$limit'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => ProductModel.fromJson(json)).toList();
    } else {
      throw ServerException(message: 'Failed to load products');
    }
  }
}
```

Then update the dependency injection:

```dart
// In injection_container.dart
sl.registerLazySingleton<ProductRemoteDataSource>(
  () => ProductApiDataSource(
    client: sl(),
    baseUrl: 'https://api.thriftly.com/v1',
  ),
);

// Add HTTP client
sl.registerLazySingleton(() => http.Client());
```

## 📝 License

This project is licensed under the MIT License.
