import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../utils/extensions.dart';

/// Price display with optional discount
class PriceTag extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final String currency;
  final TextStyle? priceStyle;
  final TextStyle? originalPriceStyle;
  final TextStyle? discountStyle;
  final bool showDiscount;
  final MainAxisAlignment alignment;

  const PriceTag({
    super.key,
    required this.price,
    this.originalPrice,
    this.currency = '\$',
    this.priceStyle,
    this.originalPriceStyle,
    this.discountStyle,
    this.showDiscount = true,
    this.alignment = MainAxisAlignment.start,
  });

  int? get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return null;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  bool get hasDiscount => discountPercentage != null && discountPercentage! > 0;

  @override
  Widget build(BuildContext context) {
    final defaultPriceStyle = priceStyle ??
        const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.neutral900,
        );

    final defaultOriginalStyle = originalPriceStyle ??
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.neutral500,
          decoration: TextDecoration.lineThrough,
        );

    return Row(
      mainAxisAlignment: alignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          price.toCurrency(symbol: currency),
          style: defaultPriceStyle,
        ),
        if (hasDiscount && originalPrice != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            originalPrice!.toCurrency(symbol: currency),
            style: defaultOriginalStyle,
          ),
          if (showDiscount) ...[
            const SizedBox(width: AppSpacing.sm),
            DiscountBadge(percentage: discountPercentage!),
          ],
        ],
      ],
    );
  }
}

/// Compact price for grid items
class CompactPriceTag extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final String currency;
  final Color? textColor;

  const CompactPriceTag({
    super.key,
    required this.price,
    this.originalPrice,
    this.currency = '\$',
    this.textColor,
  });

  bool get hasDiscount =>
      originalPrice != null && originalPrice! > price;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          price.toCurrency(symbol: currency),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textColor ?? Colors.white,
          ),
        ),
        if (hasDiscount && originalPrice != null)
          Text(
            originalPrice!.toCurrency(symbol: currency),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: (textColor ?? Colors.white).withOpacity(0.7),
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}

/// Discount percentage badge
class DiscountBadge extends StatelessWidget {
  final int percentage;
  final Color? backgroundColor;
  final Color? textColor;

  const DiscountBadge({
    super.key,
    required this.percentage,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.discount,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        '-$percentage%',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? Colors.white,
        ),
      ),
    );
  }
}

