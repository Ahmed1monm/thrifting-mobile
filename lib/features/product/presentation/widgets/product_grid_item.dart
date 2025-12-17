import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/auto_play_video.dart';
import '../../../../core/widgets/cached_image.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/seller_avatar.dart';
import '../../domain/entities/product.dart';

/// Instagram Explore-style product grid item
class ProductGridItem extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLike;
  final bool isLarge;

  const ProductGridItem({
    super.key,
    required this.product,
    this.onTap,
    this.onDoubleTap,
    this.onLike,
    this.isLarge = false,
  });

  @override
  State<ProductGridItem> createState() => _ProductGridItemState();
}

class _ProductGridItemState extends State<ProductGridItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartController;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    HapticFeedback.mediumImpact();
    widget.onDoubleTap?.call();
    widget.onLike?.call();

    setState(() => _showHeart = true);
    _heartController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          _heartController.reverse().then((_) {
            if (mounted) setState(() => _showHeart = false);
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final primaryMedia = widget.product.primaryMedia;
    final isVideo = primaryMedia.isVideo;

    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: _handleDoubleTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background - Auto-playing video or image
              if (isVideo)
                _VideoBackground(
                  videoUrl: primaryMedia.url,
                  thumbnailUrl: primaryMedia.thumbnailUrl,
                )
              else
                GradientOverlayImage(
                  imageUrl: primaryMedia.url,
                  fit: BoxFit.cover,
                  gradient: AppColors.cardGradient,
                ),

              // Gradient overlay for videos
              if (isVideo)
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                  ),
                ),

              // Media count indicator
              if (widget.product.hasMultipleMedia)
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: _MediaCountBadge(
                    count: widget.product.mediaCount,
                    hasVideo: widget.product.media.any((m) => m.isVideo),
                  ),
                ),

              // Discount badge
              if (widget.product.hasDiscount)
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: DiscountBadge(
                    percentage: widget.product.discountPercentage!,
                  ),
                ),

              // Bottom info overlay
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.all(
                    widget.isLarge ? AppSpacing.md : AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Price
                      CompactPriceTag(
                        price: widget.product.price,
                        originalPrice: widget.product.originalPrice,
                      ),

                      if (widget.isLarge) ...[
                        const SizedBox(height: AppSpacing.xs),
                        // Title
                        Text(
                          widget.product.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        // Seller info
                        Row(
                          children: [
                            SellerAvatar(
                              imageUrl: widget.product.seller.avatarUrl,
                              size: 20,
                              isVerified: widget.product.seller.isVerified,
                              showBorder: true,
                              borderColor: Colors.white.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                widget.product.seller.displayName,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Heart animation overlay
              if (_showHeart)
                Center(
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.5, end: 1.2).animate(
                      CurvedAnimation(
                        parent: _heartController,
                        curve: Curves.elasticOut,
                      ),
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 80,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Badge showing media count and type
class _MediaCountBadge extends StatelessWidget {
  final int count;
  final bool hasVideo;

  const _MediaCountBadge({
    required this.count,
    this.hasVideo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasVideo ? Icons.play_circle_outline : Icons.collections,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Auto-playing video background for grid items
class _VideoBackground extends StatelessWidget {
  final String videoUrl;
  final String? thumbnailUrl;

  const _VideoBackground({
    required this.videoUrl,
    this.thumbnailUrl,
  });

  @override
  Widget build(BuildContext context) {
    return AutoPlayVideo(
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      fit: BoxFit.cover,
      visibilityThreshold: 0.4,
    );
  }
}

/// Pinterest-style small product card for related items
class ProductMiniCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductMiniCard({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusMd),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppCachedImage(
                      imageUrl: product.primaryMedia.url,
                      fit: BoxFit.cover,
                    ),
                    if (product.hasDiscount)
                      Positioned(
                        top: AppSpacing.xs,
                        left: AppSpacing.xs,
                        child: DiscountBadge(
                          percentage: product.discountPercentage!,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.neutral800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    PriceTag(
                      price: product.price,
                      originalPrice: product.originalPrice,
                      showDiscount: false,
                      priceStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.neutral900,
                      ),
                      originalPriceStyle: const TextStyle(
                        fontSize: 11,
                        color: AppColors.neutral500,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

