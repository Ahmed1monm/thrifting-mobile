import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/cached_image.dart';
import '../../domain/entities/product.dart';

/// Product media carousel with swipe support
class ProductMediaViewer extends StatefulWidget {
  final List<ProductMedia> media;
  final VoidCallback? onDoubleTap;
  final Function(int)? onPageChanged;
  final int initialPage;

  const ProductMediaViewer({
    super.key,
    required this.media,
    this.onDoubleTap,
    this.onPageChanged,
    this.initialPage = 0,
  });

  @override
  State<ProductMediaViewer> createState() => _ProductMediaViewerState();
}

class _ProductMediaViewerState extends State<ProductMediaViewer> {
  late PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
    widget.onPageChanged?.call(page);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Media PageView
        GestureDetector(
          onDoubleTap: widget.onDoubleTap,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.media.length,
            onPageChanged: _onPageChanged,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final mediaItem = widget.media[index];

              if (mediaItem.isVideo) {
                // Video placeholder - implement with video_player
                return _VideoPlaceholder(media: mediaItem);
              }

              return Hero(
                tag: 'media_${mediaItem.id}',
                child: AppCachedImage(
                  imageUrl: mediaItem.url,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
        ),

        // Page indicator
        if (widget.media.length > 1)
          Positioned(
            bottom: AppSpacing.md,
            left: 0,
            right: 0,
            child: _PageIndicator(
              total: widget.media.length,
              current: _currentPage,
            ),
          ),
      ],
    );
  }
}

/// Page indicator dots
class _PageIndicator extends StatelessWidget {
  final int total;
  final int current;

  const _PageIndicator({
    required this.total,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final isActive = index == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive
                ? Colors.white
                : Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Video player widget for product detail page
class _VideoPlaceholder extends StatefulWidget {
  final ProductMedia media;

  const _VideoPlaceholder({required this.media});

  @override
  State<_VideoPlaceholder> createState() => _VideoPlaceholderState();
}

class _VideoPlaceholderState extends State<_VideoPlaceholder> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.media.url),
      );

      await _controller!.initialize();
      _controller!.setLooping(true);
      _controller!.setVolume(0); // Muted by default

      _controller!.addListener(_videoListener);

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        // Auto-play
        _controller!.play();
        setState(() => _isPlaying = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _hasError = true);
      }
    }
  }

  void _videoListener() {
    if (!mounted) return;
    final isPlaying = _controller!.value.isPlaying;
    if (isPlaying != _isPlaying) {
      setState(() => _isPlaying = isPlaying);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    HapticFeedback.selectionClick();
    if (_controller == null) return;

    if (_isPlaying) {
      _controller!.pause();
    } else {
      _controller!.play();
    }
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return _buildErrorView();
    }

    return GestureDetector(
      onTap: _toggleControls,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video or thumbnail
          if (_isInitialized && _controller != null)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            )
          else if (widget.media.thumbnailUrl != null)
            AppCachedImage(
              imageUrl: widget.media.thumbnailUrl!,
              fit: BoxFit.cover,
            )
          else
            Container(color: AppColors.neutral800),

          // Loading indicator
          if (!_isInitialized && !_hasError)
            const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),

          // Play/pause overlay
          AnimatedOpacity(
            opacity: _showControls || !_isPlaying ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: Center(
              child: GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
            ),
          ),

          // Progress bar and duration
          if (_isInitialized && _controller != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.6),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _formatDuration(_controller!.value.position),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: VideoProgressIndicator(
                          _controller!,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: Colors.white,
                            bufferedColor: Colors.white.withValues(alpha: 0.3),
                            backgroundColor: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDuration(_controller!.value.duration),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.media.thumbnailUrl != null)
          AppCachedImage(
            imageUrl: widget.media.thumbnailUrl!,
            fit: BoxFit.cover,
          )
        else
          Container(color: AppColors.neutral800),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Failed to load video',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact media thumbnail strip
class MediaThumbnailStrip extends StatelessWidget {
  final List<ProductMedia> media;
  final int currentIndex;
  final Function(int) onTap;

  const MediaThumbnailStrip({
    super.key,
    required this.media,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (media.length <= 1) return const SizedBox.shrink();

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: media.length,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemBuilder: (context, index) {
          final isActive = index == currentIndex;
          final item = media[index];

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap(index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: AppSpacing.sm),
              width: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(
                  color: isActive ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm - 2),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppCachedImage(
                      imageUrl: item.isVideo
                          ? (item.thumbnailUrl ?? item.url)
                          : item.url,
                      fit: BoxFit.cover,
                    ),
                    if (item.isVideo)
                      Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          color: Colors.white.withValues(alpha: 0.8),
                          size: 20,
                        ),
                      ),
                    if (!isActive)
                      Container(
                        color: Colors.black.withValues(alpha: 0.3),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

