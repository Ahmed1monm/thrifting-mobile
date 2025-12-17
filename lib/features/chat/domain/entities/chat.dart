import 'package:equatable/equatable.dart';
import '../../../product/domain/entities/product.dart';

/// Chat conversation entity
class Chat extends Equatable {
  final String id;
  final ChatParticipant otherUser;
  final Message? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;

  const Chat({
    required this.id,
    required this.otherUser,
    this.lastMessage,
    this.unreadCount = 0,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, otherUser, lastMessage, unreadCount, updatedAt];
}

/// Chat participant (user)
class ChatParticipant extends Equatable {
  final String id;
  final String username;
  final String displayName;
  final String avatarUrl;
  final bool isOnline;
  final DateTime? lastSeen;

  const ChatParticipant({
    required this.id,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    this.isOnline = false,
    this.lastSeen,
  });

  @override
  List<Object?> get props => [id, username, displayName, avatarUrl, isOnline, lastSeen];
}

/// Message entity
class Message extends Equatable {
  final String id;
  final String chatId;
  final String senderId;
  final String? text;
  final MessageType type;
  final ProductPreview? productPreview;
  final DateTime createdAt;
  final MessageStatus status;
  final DateTime? readAt;

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.text,
    required this.type,
    this.productPreview,
    required this.createdAt,
    this.status = MessageStatus.sent,
    this.readAt,
  });

  bool get isRead => status == MessageStatus.read;
  bool get isDelivered => status == MessageStatus.delivered || isRead;

  Message copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? text,
    MessageType? type,
    ProductPreview? productPreview,
    DateTime? createdAt,
    MessageStatus? status,
    DateTime? readAt,
  }) {
    return Message(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      type: type ?? this.type,
      productPreview: productPreview ?? this.productPreview,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      readAt: readAt ?? this.readAt,
    );
  }

  @override
  List<Object?> get props => [id, chatId, senderId, text, type, productPreview, createdAt, status, readAt];
}

enum MessageType { text, productShare, image }

enum MessageStatus { sending, sent, delivered, read }

/// Product preview for sharing in chat
class ProductPreview extends Equatable {
  final String productId;
  final String title;
  final String imageUrl;
  final double price;
  final double? originalPrice;

  const ProductPreview({
    required this.productId,
    required this.title,
    required this.imageUrl,
    required this.price,
    this.originalPrice,
  });

  factory ProductPreview.fromProduct(Product product) {
    return ProductPreview(
      productId: product.id,
      title: product.title,
      imageUrl: product.primaryMedia.url,
      price: product.price,
      originalPrice: product.originalPrice,
    );
  }

  @override
  List<Object?> get props => [productId, title, imageUrl, price, originalPrice];
}

