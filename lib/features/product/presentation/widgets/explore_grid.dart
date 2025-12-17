import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/product.dart';
import 'product_grid_item.dart';

/// Instagram Explore-style staggered grid
class ExploreGrid extends StatelessWidget {
  final List<Product> products;
  final Function(Product) onProductTap;
  final Function(Product) onProductDoubleTap;
  final ScrollController? scrollController;
  final bool isLoadingMore;

  const ExploreGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.onProductDoubleTap,
    this.scrollController,
    this.isLoadingMore = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.gridGap),
          sliver: SliverMasonryGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= products.length) {
                  return const SizedBox.shrink();
                }

                final product = products[index];
                final pattern = _getGridPattern(index);

                return ProductGridItem(
                  product: product,
                  isLarge: pattern.isLarge,
                  onTap: () => onProductTap(product),
                  onDoubleTap: () => onProductDoubleTap(product),
                );
              },
              childCount: products.length,
            ),
            gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
            ),
            mainAxisSpacing: AppSpacing.gridGap,
            crossAxisSpacing: AppSpacing.gridGap,
          ),
        ),

        // Loading indicator
        if (isLoadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),

        // Bottom padding
        SliverToBoxAdapter(
          child: SizedBox(height: MediaQuery.of(context).padding.bottom + 80),
        ),
      ],
    );
  }

  /// Instagram-like grid pattern
  _GridPattern _getGridPattern(int index) {
    // Pattern repeats every 12 items
    // Creates Instagram explore-like layout with varying sizes
    final patternIndex = index % 12;

    switch (patternIndex) {
      case 0:
      case 3:
      case 8:
        // Large items (2x2 equivalent visual weight)
        return const _GridPattern(isLarge: true, crossAxisCellCount: 2, mainAxisCellCount: 2);
      default:
        // Regular items (1x1)
        return const _GridPattern(isLarge: false, crossAxisCellCount: 1, mainAxisCellCount: 1);
    }
  }
}

class _GridPattern {
  final bool isLarge;
  final int crossAxisCellCount;
  final int mainAxisCellCount;

  const _GridPattern({
    required this.isLarge,
    required this.crossAxisCellCount,
    required this.mainAxisCellCount,
  });
}

/// Alternate grid implementation with more control
class ExploreStaggeredGrid extends StatelessWidget {
  final List<Product> products;
  final Function(Product) onProductTap;
  final Function(Product) onProductDoubleTap;
  final ScrollController? scrollController;
  final bool isLoadingMore;

  const ExploreStaggeredGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.onProductDoubleTap,
    this.scrollController,
    this.isLoadingMore = false,
  });

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      child: GridView.custom(
        controller: scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.all(AppSpacing.gridGap),
        gridDelegate: SliverQuiltedGridDelegate(
          crossAxisCount: 3,
          mainAxisSpacing: AppSpacing.gridGap,
          crossAxisSpacing: AppSpacing.gridGap,
          pattern: const [
            QuiltedGridTile(2, 2),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(2, 2),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
            QuiltedGridTile(1, 1),
          ],
        ),
        childrenDelegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index >= products.length) {
              if (isLoadingMore) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              return const SizedBox.shrink();
            }

            final product = products[index];
            final isLarge = _isLargeItem(index);

            return ProductGridItem(
              product: product,
              isLarge: isLarge,
              onTap: () => onProductTap(product),
              onDoubleTap: () => onProductDoubleTap(product),
            );
          },
          childCount: products.length + (isLoadingMore ? 1 : 0),
        ),
      ),
    );
  }

  bool _isLargeItem(int index) {
    // Pattern: large items at positions 0, 6 in each group of 12
    final patternIndex = index % 12;
    return patternIndex == 0 || patternIndex == 6;
  }
}

/// Sliver version of ExploreStaggeredGrid for use in CustomScrollView
class ExploreStaggeredGridSliver extends StatelessWidget {
  final List<Product> products;
  final Function(Product) onProductTap;
  final Function(Product) onProductDoubleTap;

  const ExploreStaggeredGridSliver({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.onProductDoubleTap,
  });

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index >= products.length) {
            return const SizedBox.shrink();
          }

          final product = products[index];
          final isLarge = _isLargeItem(index);

          return ProductGridItem(
            product: product,
            isLarge: isLarge,
            onTap: () => onProductTap(product),
            onDoubleTap: () => onProductDoubleTap(product),
          );
        },
        childCount: products.length,
      ),
      gridDelegate: SliverQuiltedGridDelegate(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.gridGap,
        crossAxisSpacing: AppSpacing.gridGap,
        pattern: const [
          QuiltedGridTile(2, 2),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(2, 2),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
          QuiltedGridTile(1, 1),
        ],
      ),
    );
  }

  bool _isLargeItem(int index) {
    final patternIndex = index % 12;
    return patternIndex == 0 || patternIndex == 6;
  }
}
