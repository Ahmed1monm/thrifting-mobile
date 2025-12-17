import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/chat.dart';
import '../../domain/repositories/chat_repository.dart';

// Events
abstract class ChatEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadChats extends ChatEvent {}

class LoadMessages extends ChatEvent {
  final String chatId;
  LoadMessages(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

class SendTextMessage extends ChatEvent {
  final String chatId;
  final String text;
  SendTextMessage({required this.chatId, required this.text});

  @override
  List<Object?> get props => [chatId, text];
}

class SendProductMessage extends ChatEvent {
  final String chatId;
  final ProductPreview product;
  final String? text;
  SendProductMessage({required this.chatId, required this.product, this.text});

  @override
  List<Object?> get props => [chatId, product, text];
}

class MarkChatAsRead extends ChatEvent {
  final String chatId;
  MarkChatAsRead(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

class CreateChatWithSeller extends ChatEvent {
  final String sellerId;
  final ProductPreview? productToShare;
  CreateChatWithSeller({required this.sellerId, this.productToShare});

  @override
  List<Object?> get props => [sellerId, productToShare];
}

// States
abstract class ChatState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatsLoading extends ChatState {}

class ChatsLoaded extends ChatState {
  final List<Chat> chats;
  final int totalUnread;

  ChatsLoaded({required this.chats, this.totalUnread = 0});

  @override
  List<Object?> get props => [chats, totalUnread];
}

class ChatError extends ChatState {
  final String message;
  ChatError(this.message);

  @override
  List<Object?> get props => [message];
}

class MessagesLoading extends ChatState {}

class MessagesLoaded extends ChatState {
  final String chatId;
  final ChatParticipant otherUser;
  final List<Message> messages;
  final bool isSending;

  MessagesLoaded({
    required this.chatId,
    required this.otherUser,
    required this.messages,
    this.isSending = false,
  });

  MessagesLoaded copyWith({
    String? chatId,
    ChatParticipant? otherUser,
    List<Message>? messages,
    bool? isSending,
  }) {
    return MessagesLoaded(
      chatId: chatId ?? this.chatId,
      otherUser: otherUser ?? this.otherUser,
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props => [chatId, otherUser, messages, isSending];
}

class ChatCreated extends ChatState {
  final Chat chat;
  final ProductPreview? productToShare;

  ChatCreated({required this.chat, this.productToShare});

  @override
  List<Object?> get props => [chat, productToShare];
}

// BLoC
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;

  ChatBloc({required this.repository}) : super(ChatInitial()) {
    on<LoadChats>(_onLoadChats);
    on<LoadMessages>(_onLoadMessages);
    on<SendTextMessage>(_onSendTextMessage);
    on<SendProductMessage>(_onSendProductMessage);
    on<MarkChatAsRead>(_onMarkChatAsRead);
    on<CreateChatWithSeller>(_onCreateChatWithSeller);
  }

  Future<void> _onLoadChats(LoadChats event, Emitter<ChatState> emit) async {
    emit(ChatsLoading());

    final chatsResult = await repository.getChats();
    final unreadResult = await repository.getUnreadCount();

    chatsResult.fold(
      (failure) => emit(ChatError(failure.message)),
      (chats) {
        final unreadCount = unreadResult.fold((f) => 0, (count) => count);
        emit(ChatsLoaded(chats: chats, totalUnread: unreadCount));
      },
    );
  }

  Future<void> _onLoadMessages(LoadMessages event, Emitter<ChatState> emit) async {
    emit(MessagesLoading());

    final chatsResult = await repository.getChats();
    final messagesResult = await repository.getMessages(chatId: event.chatId);

    Chat? chat;
    chatsResult.fold(
      (failure) => null,
      (chats) {
        if (chats.isEmpty) return;
        try {
          chat = chats.firstWhere((c) => c.id == event.chatId);
        } catch (_) {
          chat = chats.first;
        }
      },
    );

    messagesResult.fold(
      (failure) => emit(ChatError(failure.message)),
      (messages) {
        if (chat != null) {
          emit(MessagesLoaded(
            chatId: event.chatId,
            otherUser: chat!.otherUser,
            messages: messages,
          ));
        }
      },
    );
  }

  Future<void> _onSendTextMessage(SendTextMessage event, Emitter<ChatState> emit) async {
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      emit(currentState.copyWith(isSending: true));

      final result = await repository.sendMessage(
        chatId: event.chatId,
        text: event.text,
      );

      result.fold(
        (failure) => emit(currentState.copyWith(isSending: false)),
        (message) {
          emit(currentState.copyWith(
            messages: [...currentState.messages, message],
            isSending: false,
          ));
        },
      );
    }
  }

  Future<void> _onSendProductMessage(SendProductMessage event, Emitter<ChatState> emit) async {
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      emit(currentState.copyWith(isSending: true));

      final result = await repository.sendProductMessage(
        chatId: event.chatId,
        product: event.product,
        text: event.text,
      );

      result.fold(
        (failure) => emit(currentState.copyWith(isSending: false)),
        (message) {
          emit(currentState.copyWith(
            messages: [...currentState.messages, message],
            isSending: false,
          ));
        },
      );
    }
  }

  Future<void> _onMarkChatAsRead(MarkChatAsRead event, Emitter<ChatState> emit) async {
    await repository.markAsRead(event.chatId);
  }

  Future<void> _onCreateChatWithSeller(CreateChatWithSeller event, Emitter<ChatState> emit) async {
    final result = await repository.getOrCreateChat(event.sellerId);

    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (chat) => emit(ChatCreated(chat: chat, productToShare: event.productToShare)),
    );
  }
}

