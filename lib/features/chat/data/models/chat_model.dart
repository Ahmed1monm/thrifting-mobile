import '../../domain/entities/chat.dart';

class ChatModel extends Chat {
  const ChatModel({
    required super.id,
    required super.otherUser,
    super.lastMessage,
    super.unreadCount,
    required super.updatedAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      otherUser: ChatParticipantModel.fromJson(json['other_user'] as Map<String, dynamic>),
      lastMessage: json['last_message'] != null
          ? MessageModel.fromJson(json['last_message'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unread_count'] as int? ?? 0,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'other_user': (otherUser as ChatParticipantModel).toJson(),
      'last_message': lastMessage != null ? (lastMessage as MessageModel).toJson() : null,
      'unread_count': unreadCount,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class ChatParticipantModel extends ChatParticipant {
  const ChatParticipantModel({
    required super.id,
    required super.username,
    required super.displayName,
    required super.avatarUrl,
    super.isOnline,
    super.lastSeen,
  });

  factory ChatParticipantModel.fromJson(Map<String, dynamic> json) {
    return ChatParticipantModel(
      id: json['id'] as String,
      username: json['username'] as String,
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String,
      isOnline: json['is_online'] as bool? ?? false,
      lastSeen: json['last_seen'] != null ? DateTime.parse(json['last_seen'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'is_online': isOnline,
      'last_seen': lastSeen?.toIso8601String(),
    };
  }
}

class MessageModel extends Message {
  const MessageModel({
    required super.id,
    required super.chatId,
    required super.senderId,
    super.text,
    required super.type,
    super.productPreview,
    required super.createdAt,
    super.status,
    super.readAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      chatId: json['chat_id'] as String,
      senderId: json['sender_id'] as String,
      text: json['text'] as String?,
      type: MessageType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => MessageType.text,
      ),
      productPreview: json['product_preview'] != null
          ? ProductPreviewModel.fromJson(json['product_preview'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      status: MessageStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chat_id': chatId,
      'sender_id': senderId,
      'text': text,
      'type': type.name,
      'product_preview': productPreview != null
          ? (productPreview as ProductPreviewModel).toJson()
          : null,
      'created_at': createdAt.toIso8601String(),
      'status': status.name,
      'read_at': readAt?.toIso8601String(),
    };
  }
}

class ProductPreviewModel extends ProductPreview {
  const ProductPreviewModel({
    required super.productId,
    required super.title,
    required super.imageUrl,
    required super.price,
    super.originalPrice,
  });

  factory ProductPreviewModel.fromJson(Map<String, dynamic> json) {
    return ProductPreviewModel(
      productId: json['product_id'] as String,
      title: json['title'] as String,
      imageUrl: json['image_url'] as String,
      price: (json['price'] as num).toDouble(),
      originalPrice: json['original_price'] != null
          ? (json['original_price'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'title': title,
      'image_url': imageUrl,
      'price': price,
      'original_price': originalPrice,
    };
  }

  factory ProductPreviewModel.fromEntity(ProductPreview preview) {
    return ProductPreviewModel(
      productId: preview.productId,
      title: preview.title,
      imageUrl: preview.imageUrl,
      price: preview.price,
      originalPrice: preview.originalPrice,
    );
  }
}

