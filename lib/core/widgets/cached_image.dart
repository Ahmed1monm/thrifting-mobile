import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

/// Reusable cached network image with shimmer loading
class AppCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? errorWidget;
  final Color? shimmerBaseColor;
  final Color? shimmerHighlightColor;

  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.errorWidget,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => _ShimmerPlaceholder(
          width: width,
          height: height,
          baseColor: shimmerBaseColor,
          highlightColor: shimmerHighlightColor,
        ),
        errorWidget: (context, url, error) =>
            errorWidget ??
            _ErrorPlaceholder(
              width: width,
              height: height,
            ),
      ),
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final Color? baseColor;
  final Color? highlightColor;

  const _ShimmerPlaceholder({
    this.width,
    this.height,
    this.baseColor,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: baseColor ?? AppColors.neutral200,
      highlightColor: highlightColor ?? AppColors.neutral100,
      child: Container(
        width: width,
        height: height,
        color: AppColors.neutral200,
      ),
    );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  final double? width;
  final double? height;

  const _ErrorPlaceholder({
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.neutral200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.neutral400,
            size: 32,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Image unavailable',
            style: TextStyle(
              color: AppColors.neutral500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Image with gradient overlay
class GradientOverlayImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Gradient? gradient;
  final Widget? child;

  const GradientOverlayImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.gradient,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppCachedImage(
            imageUrl: imageUrl,
            width: width,
            height: height,
            fit: fit,
          ),
          if (gradient != null)
            Container(
              decoration: BoxDecoration(gradient: gradient),
            ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

