import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/chat.dart';

/// Abstract repository for chat operations
abstract class ChatRepository {
  /// Get all chats for current user
  Future<Either<Failure, List<Chat>>> getChats();

  /// Get or create chat with a user
  Future<Either<Failure, Chat>> getOrCreateChat(String userId);

  /// Get messages for a chat
  Future<Either<Failure, List<Message>>> getMessages({
    required String chatId,
    int limit = 50,
    String? beforeMessageId,
  });

  /// Send a text message
  Future<Either<Failure, Message>> sendMessage({
    required String chatId,
    required String text,
  });

  /// Send a product share message
  Future<Either<Failure, Message>> sendProductMessage({
    required String chatId,
    required ProductPreview product,
    String? text,
  });

  /// Mark messages as read
  Future<Either<Failure, bool>> markAsRead(String chatId);

  /// Get unread count
  Future<Either<Failure, int>> getUnreadCount();
}

