import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/chat.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_mock_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatMockDataSource dataSource;

  ChatRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, List<Chat>>> getChats() async {
    try {
      final chats = await dataSource.getChats();
      return Right(chats);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Chat>> getOrCreateChat(String userId) async {
    try {
      // Get seller data from product mock data
      final sellerData = _getSellerData(userId);
      final chat = await dataSource.getOrCreateChat(userId, sellerData);
      return Right(chat);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getMessages({
    required String chatId,
    int limit = 50,
    String? beforeMessageId,
  }) async {
    try {
      final messages = await dataSource.getMessages(chatId, limit: limit);
      return Right(messages);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> sendMessage({
    required String chatId,
    required String text,
  }) async {
    try {
      final message = await dataSource.sendMessage(chatId: chatId, text: text);
      return Right(message);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> sendProductMessage({
    required String chatId,
    required ProductPreview product,
    String? text,
  }) async {
    try {
      final message = await dataSource.sendProductMessage(
        chatId: chatId,
        product: product,
        text: text,
      );
      return Right(message);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> markAsRead(String chatId) async {
    try {
      final result = await dataSource.markAsRead(chatId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    try {
      final count = await dataSource.getUnreadCount();
      return Right(count);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Map<String, dynamic> _getSellerData(String sellerId) {
    // Mock seller data mapping
    final sellers = {
      'seller_001': {
        'id': 'seller_001',
        'username': 'vintage_vibes',
        'display_name': 'Vintage Vibes',
        'avatar_url': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
      },
      'seller_002': {
        'id': 'seller_002',
        'username': 'luxe_finds',
        'display_name': 'Luxe Finds',
        'avatar_url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
      },
      'seller_003': {
        'id': 'seller_003',
        'username': 'silk_treasures',
        'display_name': 'Silk Treasures',
        'avatar_url': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
      },
      'seller_004': {
        'id': 'seller_004',
        'username': 'sneaker_vault',
        'display_name': 'Sneaker Vault',
        'avatar_url': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200',
      },
      'seller_005': {
        'id': 'seller_005',
        'username': 'cozy_closet',
        'display_name': 'Cozy Closet',
        'avatar_url': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200',
      },
      'seller_006': {
        'id': 'seller_006',
        'username': 'golden_era',
        'display_name': 'Golden Era',
        'avatar_url': 'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=200',
      },
      'seller_007': {
        'id': 'seller_007',
        'username': 'y2k_queen',
        'display_name': 'Y2K Queen 👑',
        'avatar_url': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
      },
      'seller_008': {
        'id': 'seller_008',
        'username': 'dark_aesthetic',
        'display_name': 'Dark Aesthetic',
        'avatar_url': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
      },
      'seller_009': {
        'id': 'seller_009',
        'username': 'timeless_pieces',
        'display_name': 'Timeless Pieces',
        'avatar_url': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
      },
    };

    return sellers[sellerId] ?? {
      'id': sellerId,
      'username': 'user_$sellerId',
      'display_name': 'User',
      'avatar_url': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
    };
  }
}

