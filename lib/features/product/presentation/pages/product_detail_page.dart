import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/seller_avatar.dart';
import '../../../chat/domain/entities/chat.dart';
import '../../../chat/presentation/bloc/chat_bloc.dart';
import '../../../chat/presentation/pages/chat_conversation_page.dart';
import '../../../saved/presentation/bloc/saved_bloc.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_detail_bloc.dart';
import '../widgets/product_action_overlay.dart';
import '../widgets/product_media_viewer.dart';
import '../widgets/related_products_grid.dart';
import 'fullscreen_media_viewer.dart';

/// Pinterest-inspired product detail page
class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage>
    with SingleTickerProviderStateMixin {
  late final ProductDetailBloc _bloc;
  bool _showActionOverlay = false;
  int _currentMediaIndex = 0;

  @override
  void initState() {
    super.initState();
    _bloc = sl<ProductDetailBloc>();
    _bloc.add(LoadProductDetail(widget.product));
  }

  void _toggleActionOverlay() {
    HapticFeedback.mediumImpact();
    setState(() => _showActionOverlay = !_showActionOverlay);
  }

  void _openFullscreenViewer() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) =>
            BlocProvider.value(
          value: _bloc,
          child: FullscreenMediaViewer(
            media: widget.product.media,
            initialIndex: _currentMediaIndex,
            onLike: () => _bloc.add(ToggleProductLikeEvent(widget.product.id)),
          ),
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  void _navigateToProduct(Product product) {
    Navigator.of(context).pushReplacement(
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

  void _showSnackbar(String message, {bool isSuccess = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.info_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(message),
          ],
        ),
        backgroundColor: isSuccess ? AppColors.success : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        margin: const EdgeInsets.all(AppSpacing.lg),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleAddToCart(Product product) {
    context.read<CartBloc>().add(AddToCart(product));
    _toggleActionOverlay();
    _showSnackbar('Added to cart');
  }

  void _handleSaveProduct(Product product) {
    final savedBloc = context.read<SavedBloc>();
    final isSaved = savedBloc.isProductSaved(product.id);
    savedBloc.add(ToggleSavedProduct(product));
    _showSnackbar(isSaved ? 'Removed from saved' : 'Saved to collection');
  }

  void _handleMessageOwner(Product product) {
    final chatBloc = context.read<ChatBloc>();
    final productPreview = ProductPreview.fromProduct(product);

    // Create chat with seller and navigate
    chatBloc.add(CreateChatWithSeller(
      sellerId: product.seller.id,
      productToShare: productPreview,
    ));

    _toggleActionOverlay();

    // Listen for chat creation
    late final void Function(ChatState) listener;
    listener = (state) {
      if (state is ChatCreated && mounted) {
        chatBloc.stream.listen((_) {}).cancel(); // cancel listener
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: chatBloc,
              child: ChatConversationPage(
                chat: state.chat,
                initialProduct: state.productToShare,
              ),
            ),
          ),
        );
      }
    };

    final subscription = chatBloc.stream.listen(listener);

    // Cancel subscription after navigation
    Future.delayed(const Duration(seconds: 2), () => subscription.cancel());
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final mediaHeight = screenHeight * 0.65; // 65% for media
    final relatedHeight = screenHeight * 0.35; // 35% for related

    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<ProductDetailBloc, ProductDetailState>(
        listener: (context, state) {
          if (state is ProductDetailLoaded && state.addToCartSuccess == true) {
            _showSnackbar('Added to cart');
          }
        },
        builder: (context, state) {
          final product = state is ProductDetailLoaded
              ? state.product
              : widget.product;

          // Check if product is saved
          final isSaved = context.watch<SavedBloc>().isProductSaved(product.id);
          final displayProduct = product.copyWith(isSaved: isSaved);

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Scaffold(
              backgroundColor: AppColors.neutral900,
              body: Stack(
                children: [
                  // Main content
                  Column(
                    children: [
                      // Media section (65%)
                      SizedBox(
                        height: mediaHeight,
                        child: Stack(
                          children: [
                            // Media viewer
                            ProductMediaViewer(
                              media: displayProduct.media,
                              initialPage: _currentMediaIndex,
                              onPageChanged: (index) {
                                setState(() => _currentMediaIndex = index);
                              },
                              onDoubleTap: _openFullscreenViewer,
                            ),

                            // Top actions bar
                            _buildTopBar(displayProduct),

                            // Side actions
                            _buildSideActions(displayProduct),
                          ],
                        ),
                      ),

                      // Related products section (35%)
                      SizedBox(
                        height: relatedHeight,
                        child: state is ProductDetailLoaded
                            ? RelatedProductsGrid(
                                products: state.relatedProducts,
                                isLoading: state.isLoadingRelated,
                                onProductTap: _navigateToProduct,
                              )
                            : RelatedProductsGrid(
                                products: const [],
                                isLoading: true,
                                onProductTap: (_) {},
                              ),
                      ),
                    ],
                  ),

                  // Action overlay
                  if (_showActionOverlay)
                    ProductActionOverlay(
                      product: displayProduct,
                      onClose: _toggleActionOverlay,
                      onBuyNow: () {
                        // TODO: Navigate to checkout
                        _showSnackbar('Checkout coming soon!', isSuccess: false);
                      },
                      onAddToCart: () => _handleAddToCart(displayProduct),
                      onMessageOwner: () => _handleMessageOwner(displayProduct),
                      onSave: () => _handleSaveProduct(displayProduct),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopBar(Product product) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + AppSpacing.sm,
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.5),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          children: [
            // Back button
            ActionButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.of(context).pop(),
              backgroundColor: Colors.black.withValues(alpha: 0.3),
              iconColor: Colors.white,
              showShadow: false,
            ),

            const Spacer(),

            // Seller avatar
            SellerAvatar(
              imageUrl: product.seller.avatarUrl,
              size: 36,
              isVerified: product.seller.isVerified,
              onTap: () {
                // TODO: Navigate to seller profile
              },
            ),

            const SizedBox(width: AppSpacing.sm),

            // Action button
            ActionButton(
              icon: Icons.more_horiz_rounded,
              onTap: _toggleActionOverlay,
              backgroundColor: Colors.black.withValues(alpha: 0.3),
              iconColor: Colors.white,
              showShadow: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSideActions(Product product) {
    return Positioned(
      right: AppSpacing.md,
      bottom: AppSpacing.xxl,
      child: Column(
        children: [
          // Like button
          _SideActionButton(
            icon: product.isLiked
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: _formatCount(product.likesCount),
            isActive: product.isLiked,
            activeColor: AppColors.like,
            onTap: () => _bloc.add(ToggleProductLikeEvent(product.id)),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Comment/Message button
          _SideActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Chat',
            onTap: () => _handleMessageOwner(product),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Save button
          _SideActionButton(
            icon: product.isSaved
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            label: _formatCount(product.savesCount),
            isActive: product.isSaved,
            activeColor: AppColors.save,
            onTap: () => _handleSaveProduct(product),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Share button
          _SideActionButton(
            icon: Icons.share_rounded,
            label: 'Share',
            onTap: () {
              // TODO: Share
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          // Buy button
          ActionButton(
            icon: Icons.shopping_bag_rounded,
            onTap: _toggleActionOverlay,
            backgroundColor: AppColors.primary,
            iconColor: Colors.white,
            size: 48,
            iconSize: 24,
          ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

class _SideActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isActive;
  final Color? activeColor;

  const _SideActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.isActive = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive ? (activeColor ?? Colors.white) : Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
