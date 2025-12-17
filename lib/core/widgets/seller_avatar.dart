import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import 'cached_image.dart';

/// Seller avatar with optional verification badge
class SellerAvatar extends StatelessWidget {
  final String imageUrl;
  final double size;
  final bool isVerified;
  final bool showBorder;
  final Color? borderColor;
  final VoidCallback? onTap;

  const SellerAvatar({
    super.key,
    required this.imageUrl,
    this.size = 40,
    this.isVerified = false,
    this.showBorder = true,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size + (showBorder ? 4 : 0),
        height: size + (showBorder ? 4 : 0),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: showBorder
                    ? Border.all(
                        color: borderColor ?? Colors.white,
                        width: 2,
                      )
                    : null,
              ),
              child: ClipOval(
                child: AppCachedImage(
                  imageUrl: imageUrl,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (isVerified)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.35,
                  height: size * 0.35,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.check,
                    size: size * 0.2,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Seller info row with avatar, name, and stats
class SellerInfoRow extends StatelessWidget {
  final String avatarUrl;
  final String displayName;
  final String username;
  final bool isVerified;
  final int? totalSales;
  final double? rating;
  final VoidCallback? onTap;
  final Color? textColor;

  const SellerInfoRow({
    super.key,
    required this.avatarUrl,
    required this.displayName,
    required this.username,
    this.isVerified = false,
    this.totalSales,
    this.rating,
    this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = textColor ?? AppColors.neutral900;

    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          SellerAvatar(
            imageUrl: avatarUrl,
            size: 36,
            isVerified: isVerified,
            showBorder: false,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isVerified) ...[
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.verified,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
                Row(
                  children: [
                    Text(
                      '@$username',
                      style: TextStyle(
                        fontSize: 12,
                        color: color.withOpacity(0.6),
                      ),
                    ),
                    if (totalSales != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '$totalSales sales',
                        style: TextStyle(
                          fontSize: 12,
                          color: color.withOpacity(0.6),
                        ),
                      ),
                    ],
                    if (rating != null && rating! > 0) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        Icons.star,
                        size: 12,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        rating!.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12,
                          color: color.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

