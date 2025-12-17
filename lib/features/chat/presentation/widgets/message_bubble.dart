import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/cached_image.dart';
import '../../domain/entities/chat.dart';
import 'product_preview_card.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final bool showAvatar;
  final String? otherUserAvatar;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.showAvatar = false,
    this.otherUserAvatar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: AppSpacing.xxs,
        bottom: showAvatar ? AppSpacing.sm : AppSpacing.xxs,
      ),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar (for other user)
          if (!isMe)
            SizedBox(
              width: 28,
              child: showAvatar && otherUserAvatar != null
                  ? ClipOval(
                      child: AppCachedImage(
                        imageUrl: otherUserAvatar!,
                        width: 24,
                        height: 24,
                      ),
                    )
                  : null,
            ),

          const SizedBox(width: AppSpacing.xs),

          // Message content
          Flexible(
            child: _buildMessageContent(),
          ),

          const SizedBox(width: AppSpacing.xs),

          // Spacer for alignment (for my messages)
          if (isMe) const SizedBox(width: 28),
        ],
      ),
    );
  }

  Widget _buildMessageContent() {
    if (message.type == MessageType.productShare) {
      return Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (message.productPreview != null)
            ProductPreviewCard(
              product: message.productPreview!,
              isMe: isMe,
            ),
          if (message.text != null && message.text!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: _buildTextBubble(),
            ),
        ],
      );
    }

    return _buildTextBubble();
  }

  Widget _buildTextBubble() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primary : AppColors.neutral100,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(AppSpacing.radiusLg),
          topRight: const Radius.circular(AppSpacing.radiusLg),
          bottomLeft: Radius.circular(isMe ? AppSpacing.radiusLg : AppSpacing.radiusXs),
          bottomRight: Radius.circular(isMe ? AppSpacing.radiusXs : AppSpacing.radiusLg),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            message.text ?? '',
            style: TextStyle(
              fontSize: 15,
              color: isMe ? Colors.white : AppColors.neutral900,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(message.createdAt),
                style: TextStyle(
                  fontSize: 10,
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.7)
                      : AppColors.neutral500,
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 4),
                _buildStatusIcon(),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon() {
    IconData icon;
    Color color = Colors.white.withValues(alpha: 0.7);

    switch (message.status) {
      case MessageStatus.sending:
        icon = Icons.access_time;
        break;
      case MessageStatus.sent:
        icon = Icons.check;
        break;
      case MessageStatus.delivered:
        icon = Icons.done_all;
        break;
      case MessageStatus.read:
        icon = Icons.done_all;
        color = Colors.white;
        break;
    }

    return Icon(icon, size: 14, color: color);
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

