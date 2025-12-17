import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../constants/app_colors.dart';
import 'cached_image.dart';

/// Auto-playing video widget that plays when visible on screen
/// Similar to Instagram Explore page behavior
class AutoPlayVideo extends StatefulWidget {
  final String videoUrl;
  final String? thumbnailUrl;
  final BoxFit fit;
  final bool showPlayIcon;
  final VoidCallback? onTap;
  final double visibilityThreshold;

  const AutoPlayVideo({
    super.key,
    required this.videoUrl,
    this.thumbnailUrl,
    this.fit = BoxFit.cover,
    this.showPlayIcon = false,
    this.onTap,
    this.visibilityThreshold = 0.5,
  });

  @override
  State<AutoPlayVideo> createState() => _AutoPlayVideoState();
}

class _AutoPlayVideoState extends State<AutoPlayVideo> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isVisible = false;
  bool _hasError = false;
  String _uniqueKey = '';

  @override
  void initState() {
    super.initState();
    _uniqueKey = 'video_${widget.videoUrl.hashCode}_${DateTime.now().millisecondsSinceEpoch}';
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );

      await _controller!.initialize();
      _controller!.setLooping(true);
      _controller!.setVolume(0); // Muted by default like Instagram

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        // If already visible, start playing
        if (_isVisible) {
          _controller!.play();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    final visibleFraction = info.visibleFraction;
    final shouldPlay = visibleFraction >= widget.visibilityThreshold;

    if (shouldPlay != _isVisible) {
      _isVisible = shouldPlay;

      if (_isInitialized && _controller != null) {
        if (shouldPlay) {
          _controller!.play();
        } else {
          _controller!.pause();
        }
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(_uniqueKey),
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Thumbnail or video
            if (_isInitialized && _controller != null && !_hasError)
              _buildVideo()
            else
              _buildThumbnail(),

            // Loading indicator
            if (!_isInitialized && !_hasError)
              Center(
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // Video indicator icon
            if (_isInitialized || widget.showPlayIcon)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideo() {
    return ClipRect(
      child: FittedBox(
        fit: widget.fit,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: _controller!.value.size.width,
          height: _controller!.value.size.height,
          child: VideoPlayer(_controller!),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    if (widget.thumbnailUrl != null) {
      return AppCachedImage(
        imageUrl: widget.thumbnailUrl!,
        fit: widget.fit,
      );
    }

    return Container(
      color: AppColors.neutral200,
      child: Center(
        child: Icon(
          Icons.play_circle_outline_rounded,
          size: 48,
          color: AppColors.neutral400,
        ),
      ),
    );
  }
}

/// Simpler video thumbnail with play indicator
/// For use in smaller grid items where auto-play might be too heavy
class VideoThumbnail extends StatelessWidget {
  final String? thumbnailUrl;
  final BoxFit fit;
  final VoidCallback? onTap;

  const VideoThumbnail({
    super.key,
    this.thumbnailUrl,
    this.fit = BoxFit.cover,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumbnailUrl != null)
            AppCachedImage(
              imageUrl: thumbnailUrl!,
              fit: fit,
            )
          else
            Container(
              color: AppColors.neutral200,
            ),

          // Play icon overlay
          Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),

          // Video indicator
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.videocam_rounded,
                    color: Colors.white,
                    size: 12,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

