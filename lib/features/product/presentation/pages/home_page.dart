import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../chat/presentation/bloc/chat_bloc.dart';
import '../../../chat/presentation/pages/chats_list_page.dart';
import '../../../saved/presentation/bloc/saved_bloc.dart';
import '../../../saved/presentation/pages/saved_page.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../domain/entities/product.dart';
import '../bloc/explore_bloc.dart';
import '../widgets/explore_grid.dart';
import 'product_detail_page.dart';

/// Home page with Instagram Explore-style grid
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Load initial products
    context.read<ExploreBloc>().add(const LoadExploreProducts());
    
    // Load chat unread count
    context.read<ChatBloc>().add(LoadChats());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ExploreBloc>().add(const LoadMoreExploreProducts());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _navigateToProduct(Product product) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ProductDetailPage(product: product),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _navigateToSaved() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SavedPage()),
    );
  }

  void _navigateToCart() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CartPage()),
    );
  }

  void _navigateToChats() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ChatsListPage()),
    );
  }

  void _handleDoubleTap(Product product) {
    context.read<ExploreBloc>().add(ToggleLike(product.id));
  }

  Future<void> _onRefresh() async {
    context.read<ExploreBloc>().add(const LoadExploreProducts(refresh: true));
    await Future.delayed(const Duration(milliseconds: 800));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocBuilder<ExploreBloc, ExploreState>(
          builder: (context, state) {
            if (state is ExploreLoading) {
              return _buildLoadingState();
            }

            if (state is ExploreError) {
              return _buildErrorState(state.message);
            }

            if (state is ExploreLoaded) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                color: AppColors.primary,
                backgroundColor: AppColors.surface,
                displacement: 60,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    // Scrollable App Bar
                    SliverToBoxAdapter(
                      child: SafeArea(
                        bottom: false,
                        child: _buildAppBar(),
                      ),
                    ),

                    // Products Grid
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      sliver: ExploreStaggeredGridSliver(
                        products: state.products,
                        onProductTap: _navigateToProduct,
                        onProductDoubleTap: _handleDoubleTap,
                      ),
                    ),

                    // Loading more indicator
                    if (state.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      ),

                    // Bottom padding
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.xxl),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          // Logo/Title
          Text(
            AppStrings.appName,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.neutral900,
              letterSpacing: -0.5,
            ),
          ),

          const Spacer(),

          // Search button
          _AppBarIconButton(
            icon: Icons.search_rounded,
            onTap: () {
              // TODO: Navigate to search
            },
          ),

          const SizedBox(width: AppSpacing.sm),

          // Saved products (heart icon)
          BlocBuilder<SavedBloc, SavedState>(
            builder: (context, state) {
              int savedCount = 0;
              if (state is SavedLoaded) {
                savedCount = state.products.length;
              }
              return _AppBarIconButton(
                icon: Icons.favorite_border_rounded,
                activeIcon: Icons.favorite_rounded,
                isActive: savedCount > 0,
                onTap: _navigateToSaved,
                badge: savedCount > 0 ? savedCount : null,
              );
            },
          ),

          const SizedBox(width: AppSpacing.sm),

          // Cart
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              int cartCount = 0;
              if (state is CartLoaded) {
                cartCount = state.itemCount;
              }
              return _AppBarIconButton(
                icon: Icons.shopping_bag_outlined,
                activeIcon: Icons.shopping_bag_rounded,
                isActive: cartCount > 0,
                onTap: _navigateToCart,
                badge: cartCount > 0 ? cartCount : null,
              );
            },
          ),

          const SizedBox(width: AppSpacing.sm),

          // Messages
          BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              int unreadCount = 0;
              if (state is ChatsLoaded) {
                unreadCount = state.totalUnread;
              }
              return _AppBarIconButton(
                icon: Icons.chat_bubble_outline_rounded,
                activeIcon: Icons.chat_bubble_rounded,
                isActive: unreadCount > 0,
                onTap: _navigateToChats,
                badge: unreadCount > 0 ? unreadCount : null,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
        strokeWidth: 2,
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 64,
              color: AppColors.neutral400,
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.neutral800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.neutral500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                context.read<ExploreBloc>().add(const LoadExploreProducts());
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final IconData? activeIcon;
  final bool isActive;
  final VoidCallback onTap;
  final int? badge;

  const _AppBarIconButton({
    required this.icon,
    this.activeIcon,
    this.isActive = false,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withValues(alpha: 0.1) : AppColors.neutral100,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              isActive ? (activeIcon ?? icon) : icon,
              size: 22,
              color: isActive ? AppColors.primary : AppColors.neutral700,
            ),
            if (badge != null && badge! > 0)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.background,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      badge! > 99 ? '99+' : badge.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
