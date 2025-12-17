import '../models/chat_model.dart';
import '../../domain/entities/chat.dart';

/// Mock data source for chat - Replace with real API later
class ChatMockDataSource {
  // Current user ID (mock)
  static const String currentUserId = 'current_user';

  // In-memory storage for chats and messages
  final Map<String, ChatModel> _chats = {};
  final Map<String, List<MessageModel>> _messages = {};

  ChatMockDataSource() {
    _initializeMockData();
  }

  void _initializeMockData() {
    // Mock chat with seller_001 (Vintage Vibes)
    final chat1 = ChatModel(
      id: 'chat_001',
      otherUser: const ChatParticipantModel(
        id: 'seller_001',
        username: 'vintage_vibes',
        displayName: 'Vintage Vibes',
        avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
        isOnline: true,
      ),
      lastMessage: MessageModel(
        id: 'msg_001_5',
        chatId: 'chat_001',
        senderId: 'seller_001',
        text: 'Yes, it\'s still available! Would you like me to hold it for you?',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
        status: MessageStatus.read,
        readAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      unreadCount: 0,
      updatedAt: DateTime.now().subtract(const Duration(minutes: 15)),
    );

    _chats['chat_001'] = chat1;
    _messages['chat_001'] = [
      MessageModel(
        id: 'msg_001_1',
        chatId: 'chat_001',
        senderId: currentUserId,
        type: MessageType.productShare,
        productPreview: const ProductPreviewModel(
          productId: 'prod_001',
          title: 'Vintage Levi\'s 501 High-Waisted Jeans',
          imageUrl: 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=800',
          price: 45.00,
          originalPrice: 89.00,
        ),
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        status: MessageStatus.read,
        readAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 55)),
      ),
      MessageModel(
        id: 'msg_001_2',
        chatId: 'chat_001',
        senderId: currentUserId,
        text: 'Hi! Is this still available?',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        status: MessageStatus.read,
        readAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 55)),
      ),
      MessageModel(
        id: 'msg_001_3',
        chatId: 'chat_001',
        senderId: 'seller_001',
        text: 'Hi there! 👋',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 50)),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: 'msg_001_4',
        chatId: 'chat_001',
        senderId: 'seller_001',
        text: 'Thanks for reaching out about the Levi\'s!',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 49)),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: 'msg_001_5',
        chatId: 'chat_001',
        senderId: 'seller_001',
        text: 'Yes, it\'s still available! Would you like me to hold it for you?',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
        status: MessageStatus.read,
        readAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
    ];

    // Mock chat with seller_002 (Luxe Finds)
    final chat2 = ChatModel(
      id: 'chat_002',
      otherUser: ChatParticipantModel(
        id: 'seller_002',
        username: 'luxe_finds',
        displayName: 'Luxe Finds',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      lastMessage: MessageModel(
        id: 'msg_002_3',
        chatId: 'chat_002',
        senderId: 'seller_002',
        text: 'The Coach bag is in perfect condition. I can send more photos if you\'d like!',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        status: MessageStatus.delivered,
      ),
      unreadCount: 1,
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    );

    _chats['chat_002'] = chat2;
    _messages['chat_002'] = [
      MessageModel(
        id: 'msg_002_1',
        chatId: 'chat_002',
        senderId: currentUserId,
        type: MessageType.productShare,
        productPreview: const ProductPreviewModel(
          productId: 'prod_002',
          title: 'Designer Coach Leather Crossbody Bag',
          imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=800',
          price: 125.00,
          originalPrice: 295.00,
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: 'msg_002_2',
        chatId: 'chat_002',
        senderId: currentUserId,
        text: 'Hello! What\'s the condition of this bag?',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: 'msg_002_3',
        chatId: 'chat_002',
        senderId: 'seller_002',
        text: 'The Coach bag is in perfect condition. I can send more photos if you\'d like!',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        status: MessageStatus.delivered,
      ),
    ];

    // Mock chat with seller_004 (Sneaker Vault)
    final chat3 = ChatModel(
      id: 'chat_003',
      otherUser: const ChatParticipantModel(
        id: 'seller_004',
        username: 'sneaker_vault',
        displayName: 'Sneaker Vault',
        avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200',
        isOnline: true,
      ),
      lastMessage: MessageModel(
        id: 'msg_003_2',
        chatId: 'chat_003',
        senderId: currentUserId,
        text: 'Great, I\'ll take them! 🙌',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        status: MessageStatus.read,
        readAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      unreadCount: 0,
      updatedAt: DateTime.now().subtract(const Duration(days: 3)),
    );

    _chats['chat_003'] = chat3;
    _messages['chat_003'] = [
      MessageModel(
        id: 'msg_003_1',
        chatId: 'chat_003',
        senderId: 'seller_004',
        text: 'The Jordans are 100% authentic, I can provide receipt!',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(days: 3, hours: 1)),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: 'msg_003_2',
        chatId: 'chat_003',
        senderId: currentUserId,
        text: 'Great, I\'ll take them! 🙌',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        status: MessageStatus.read,
        readAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  Future<List<ChatModel>> getChats() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final chats = _chats.values.toList();
    chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return chats;
  }

  Future<ChatModel> getOrCreateChat(String sellerId, Map<String, dynamic> sellerData) async {
    await Future.delayed(const Duration(milliseconds: 300));

    // Check if chat already exists
    for (final chat in _chats.values) {
      if (chat.otherUser.id == sellerId) {
        return chat;
      }
    }

    // Create new chat
    final chatId = 'chat_${DateTime.now().millisecondsSinceEpoch}';
    final newChat = ChatModel(
      id: chatId,
      otherUser: ChatParticipantModel(
        id: sellerData['id'] as String,
        username: sellerData['username'] as String,
        displayName: sellerData['display_name'] as String,
        avatarUrl: sellerData['avatar_url'] as String,
        isOnline: false,
      ),
      unreadCount: 0,
      updatedAt: DateTime.now(),
    );

    _chats[chatId] = newChat;
    _messages[chatId] = [];

    return newChat;
  }

  Future<List<MessageModel>> getMessages(String chatId, {int limit = 50}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _messages[chatId] ?? [];
  }

  Future<MessageModel> sendMessage({
    required String chatId,
    required String text,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final message = MessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUserId,
      text: text,
      type: MessageType.text,
      createdAt: DateTime.now(),
      status: MessageStatus.sent,
    );

    _messages[chatId] = [...(_messages[chatId] ?? []), message];
    _updateChatLastMessage(chatId, message);

    // Simulate delivery after a short delay
    Future.delayed(const Duration(seconds: 1), () {
      _updateMessageStatus(chatId, message.id, MessageStatus.delivered);
    });

    return message;
  }

  Future<MessageModel> sendProductMessage({
    required String chatId,
    required ProductPreview product,
    String? text,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final message = MessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUserId,
      text: text,
      type: MessageType.productShare,
      productPreview: ProductPreviewModel.fromEntity(product),
      createdAt: DateTime.now(),
      status: MessageStatus.sent,
    );

    _messages[chatId] = [...(_messages[chatId] ?? []), message];
    _updateChatLastMessage(chatId, message);

    return message;
  }

  Future<bool> markAsRead(String chatId) async {
    await Future.delayed(const Duration(milliseconds: 100));

    if (_chats.containsKey(chatId)) {
      final chat = _chats[chatId]!;
      _chats[chatId] = ChatModel(
        id: chat.id,
        otherUser: chat.otherUser as ChatParticipantModel,
        lastMessage: chat.lastMessage as MessageModel?,
        unreadCount: 0,
        updatedAt: chat.updatedAt,
      );
    }

    return true;
  }

  Future<int> getUnreadCount() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _chats.values.fold<int>(0, (sum, chat) => sum + chat.unreadCount);
  }

  void _updateChatLastMessage(String chatId, MessageModel message) {
    if (_chats.containsKey(chatId)) {
      final chat = _chats[chatId]!;
      _chats[chatId] = ChatModel(
        id: chat.id,
        otherUser: chat.otherUser as ChatParticipantModel,
        lastMessage: message,
        unreadCount: chat.unreadCount,
        updatedAt: DateTime.now(),
      );
    }
  }

  void _updateMessageStatus(String chatId, String messageId, MessageStatus status) {
    if (_messages.containsKey(chatId)) {
      _messages[chatId] = _messages[chatId]!.map((msg) {
        if (msg.id == messageId) {
          return MessageModel(
            id: msg.id,
            chatId: msg.chatId,
            senderId: msg.senderId,
            text: msg.text,
            type: msg.type,
            productPreview: msg.productPreview as ProductPreviewModel?,
            createdAt: msg.createdAt,
            status: status,
            readAt: status == MessageStatus.read ? DateTime.now() : msg.readAt,
          );
        }
        return msg;
      }).toList();
    }
  }

  // Get messages with read receipts info
  MessageModel? getLastReadMessage(String chatId, String recipientId) {
    final messages = _messages[chatId];
    if (messages == null || messages.isEmpty) return null;

    // Find last message from current user that was read by recipient
    for (int i = messages.length - 1; i >= 0; i--) {
      final msg = messages[i];
      if (msg.senderId == currentUserId && msg.status == MessageStatus.read) {
        return msg;
      }
    }
    return null;
  }
}

