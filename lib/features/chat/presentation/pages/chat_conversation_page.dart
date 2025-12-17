import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/cached_image.dart';
import '../../domain/entities/chat.dart';
import '../bloc/chat_bloc.dart';
import '../widgets/message_bubble.dart';

class ChatConversationPage extends StatefulWidget {
  final Chat chat;
  final ProductPreview? initialProduct;

  const ChatConversationPage({
    super.key,
    required this.chat,
    this.initialProduct,
  });

  @override
  State<ChatConversationPage> createState() => _ChatConversationPageState();
}

class _ChatConversationPageState extends State<ChatConversationPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    context.read<ChatBloc>().add(LoadMessages(widget.chat.id));
    context.read<ChatBloc>().add(MarkChatAsRead(widget.chat.id));

    // Send initial product if provided
    if (widget.initialProduct != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendProductMessage(widget.initialProduct!);
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();
    context.read<ChatBloc>().add(SendTextMessage(
      chatId: widget.chat.id,
      text: text,
    ));
    _textController.clear();

    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _sendProductMessage(ProductPreview product) {
    context.read<ChatBloc>().add(SendProductMessage(
      chatId: widget.chat.id,
      product: product,
      text: 'Hi! Is this still available?',
    ));

    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: BlocConsumer<ChatBloc, ChatState>(
              listener: (context, state) {
                if (state is MessagesLoaded) {
                  Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
                }
              },
              builder: (context, state) {
                if (state is MessagesLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (state is MessagesLoaded) {
                  return _buildMessagesList(state);
                }

                return const SizedBox.shrink();
              },
            ),
          ),

          // Input
          _buildMessageInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leadingWidth: 40,
      titleSpacing: AppSpacing.sm,
      title: Row(
        children: [
          Stack(
            children: [
              ClipOval(
                child: AppCachedImage(
                  imageUrl: widget.chat.otherUser.avatarUrl,
                  width: 36,
                  height: 36,
                ),
              ),
              if (widget.chat.otherUser.isOnline)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chat.otherUser.displayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  widget.chat.otherUser.isOnline
                      ? 'Active now'
                      : _formatLastSeen(widget.chat.otherUser.lastSeen),
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.chat.otherUser.isOnline
                        ? AppColors.success
                        : AppColors.neutral500,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildMessagesList(MessagesLoaded state) {
    if (state.messages.isEmpty) {
      return _buildEmptyChat();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];
        final isMe = message.senderId == 'current_user';
        final showAvatar = _shouldShowAvatar(state.messages, index, isMe);
        final isLastReadByRecipient = _isLastReadByRecipient(state.messages, index);

        return Column(
          children: [
            // Date separator
            if (_shouldShowDateSeparator(state.messages, index))
              _buildDateSeparator(message.createdAt),

            MessageBubble(
              message: message,
              isMe: isMe,
              showAvatar: showAvatar,
              otherUserAvatar: state.otherUser.avatarUrl,
            ),

            // Read receipt (Messenger style)
            if (isMe && isLastReadByRecipient)
              _buildReadReceipt(state.otherUser.avatarUrl),
          ],
        );
      },
    );
  }

  Widget _buildEmptyChat() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipOval(
            child: AppCachedImage(
              imageUrl: widget.chat.otherUser.avatarUrl,
              width: 80,
              height: 80,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            widget.chat.otherUser.displayName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.neutral800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '@${widget.chat.otherUser.username}',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.neutral500,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Start a conversation',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.neutral500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Text(
        _formatDate(date),
        style: TextStyle(
          fontSize: 12,
          color: AppColors.neutral500,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildReadReceipt(String avatarUrl) {
    return Padding(
      padding: const EdgeInsets.only(
        right: AppSpacing.sm,
        top: AppSpacing.xxs,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ClipOval(
            child: AppCachedImage(
              imageUrl: avatarUrl,
              width: 14,
              height: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Attachment button
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: AppColors.primary),
            onPressed: () {
              // TODO: Add attachment options
            },
          ),

          // Text input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                maxLines: 4,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Message...',
                  hintStyle: TextStyle(color: AppColors.neutral500),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          // Send button
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _shouldShowAvatar(List<Message> messages, int index, bool isMe) {
    if (isMe) return false;
    if (index == messages.length - 1) return true;

    final nextMessage = messages[index + 1];
    return nextMessage.senderId != messages[index].senderId;
  }

  bool _shouldShowDateSeparator(List<Message> messages, int index) {
    if (index == 0) return true;

    final current = messages[index].createdAt;
    final previous = messages[index - 1].createdAt;

    return current.day != previous.day ||
        current.month != previous.month ||
        current.year != previous.year;
  }

  bool _isLastReadByRecipient(List<Message> messages, int index) {
    final message = messages[index];
    if (message.senderId != 'current_user') return false;
    if (message.status != MessageStatus.read) return false;

    // Check if this is the last read message from me
    for (int i = index + 1; i < messages.length; i++) {
      final nextMsg = messages[i];
      if (nextMsg.senderId == 'current_user' && nextMsg.status == MessageStatus.read) {
        return false;
      }
    }
    return true;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[date.weekday - 1];
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatLastSeen(DateTime? lastSeen) {
    if (lastSeen == null) return 'Offline';

    final diff = DateTime.now().difference(lastSeen);

    if (diff.inMinutes < 1) return 'Active now';
    if (diff.inMinutes < 60) return 'Active ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Active ${diff.inHours}h ago';

    return 'Active ${diff.inDays}d ago';
  }
}

