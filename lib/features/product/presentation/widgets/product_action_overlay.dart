import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/seller_avatar.dart';
import '../../domain/entities/product.dart';

/// Full-screen product action overlay
class ProductActionOverlay extends StatefulWidget {
  final Product product;
  final VoidCallback onClose;
  final VoidCallback? onBuyNow;
  final VoidCallback? onAddToCart;
  final VoidCallback? onMessageOwner;
  final VoidCallback? onSave;

  const ProductActionOverlay({
    super.key,
    required this.product,
    required this.onClose,
    this.onBuyNow,
    this.onAddToCart,
    this.onMessageOwner,
    this.onSave,
  });

  @override
  State<ProductActionOverlay> createState() => _ProductActionOverlayState();
}

class _ProductActionOverlayState extends State<ProductActionOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    HapticFeedback.lightImpact();
    await _controller.reverse();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return GestureDetector(
      onTap: _close,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          color: Colors.black.withOpacity(0.85),
          child: SafeArea(
            child: GestureDetector(
              onTap: () {}, // Prevent tap through
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  child: Column(
                    children: [
                      // Close button
                      Align(
                        alignment: Alignment.topRight,
                        child: ActionButton(
                          icon: Icons.close_rounded,
                          onTap: _close,
                          backgroundColor: Colors.white.withOpacity(0.1),
                          iconColor: Colors.white,
                          showShadow: false,
                        ),
                      ),

                      const Spacer(),

                      // Product details card
                      _buildProductCard(product),

                      const SizedBox(height: AppSpacing.xxl),

                      // Action buttons
                      _buildActionButtons(),

                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Seller info
          SellerInfoRow(
            avatarUrl: product.seller.avatarUrl,
            displayName: product.seller.displayName,
            username: product.seller.username,
            isVerified: product.seller.isVerified,
            totalSales: product.seller.totalSales,
            rating: product.seller.rating,
            textColor: Colors.white,
          ),

          const SizedBox(height: AppSpacing.xl),

          // Product title
          Text(
            product.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.3,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Price section
          _buildPriceSection(product),

          const SizedBox(height: AppSpacing.xl),

          // Product details
          _buildDetailsList(product),
        ],
      ),
    );
  }

  Widget _buildPriceSection(Product product) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.2),
            AppColors.primaryDark.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Price',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                PriceTag(
                  price: product.price,
                  originalPrice: product.originalPrice,
                  priceStyle: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  originalPriceStyle: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                    decoration: TextDecoration.lineThrough,
                  ),
                  discountStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (product.hasFreeShipping)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Text(
                    AppStrings.freeShipping,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailsList(Product product) {
    return Column(
      children: [
        _DetailRow(
          icon: Icons.checkroom_rounded,
          label: 'Condition',
          value: product.condition.label,
        ),
        _DetailRow(
          icon: Icons.straighten_rounded,
          label: 'Size',
          value: product.size,
        ),
        _DetailRow(
          icon: Icons.sell_rounded,
          label: 'Brand',
          value: product.brand,
        ),
        _DetailRow(
          icon: Icons.category_rounded,
          label: 'Category',
          value: product.category,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Primary actions row
        Row(
          children: [
            Expanded(
              child: PrimaryActionButton(
                label: AppStrings.buyNow,
                icon: Icons.flash_on_rounded,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onBuyNow?.call();
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: PrimaryActionButton(
                label: AppStrings.addToCart,
                icon: Icons.shopping_bag_outlined,
                isOutlined: true,
                backgroundColor: Colors.white,
                textColor: AppColors.primary,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onAddToCart?.call();
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        // Secondary actions row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SecondaryActionButton(
              icon: Icons.chat_bubble_outline_rounded,
              label: AppStrings.messageOwner,
              onTap: widget.onMessageOwner,
            ),
            const SizedBox(width: AppSpacing.xxl),
            _SecondaryActionButton(
              icon: widget.product.isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              label: widget.product.isSaved ? AppStrings.saved : AppStrings.save,
              isActive: widget.product.isSaved,
              onTap: widget.onSave,
            ),
            const SizedBox(width: AppSpacing.xxl),
            _SecondaryActionButton(
              icon: Icons.share_rounded,
              label: AppStrings.share,
              onTap: () {
                // TODO: Share
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.white.withOpacity(0.6),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isActive;

  const _SecondaryActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive ? AppColors.save : Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}

