import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'chat_event.dart';
import 'chat_state.dart';
import '../../domain/usecases/get_chats_usecase.dart';
import 'package:chatapp/features/chat/domain/usecases/stream_chats_usecase.dart'; // 1. Corrected import
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/create_chat_usecase.dart';
import '../../../../core/errors/failures.dart';
import 'dart:async'; // For StreamSubscription

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetChatsUseCase getChatsUseCase;
  final StreamMessagesUseCase streamMessagesUseCase; // 2. Corrected use case name
  final SendMessageUseCase sendMessageUseCase;
  final CreateChatUseCase createChatUseCase;

  // 3. Declare the subscription for managing the message stream
  StreamSubscription? _messagesSubscription;

  ChatBloc({
    required this.getChatsUseCase,
    required this.streamMessagesUseCase, // Use the correct name
    required this.sendMessageUseCase,
    required this.createChatUseCase,
  }) : super(ChatInitial()) {
    on<LoadChatsEvent>(_onLoadChats);
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<CreateChatEvent>(_onCreateChat);
    // 4. Add handlers for the new internal events
    on<MessagesUpdatedEvent>(_onMessagesUpdated);
    on<ChatErrorEvent>(_onChatError);
    on<StopMessagesStreamEvent>(_onStopMessagesStream);
  }

  Future<void> _onLoadChats(LoadChatsEvent event, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    final result = await getChatsUseCase(GetChatsParams(userId: event.userId));
    result.fold(
          (failure) => emit(ChatError(message: _mapFailureToMessage(failure))),
          (chats) => emit(ChatsLoaded(chats: chats)),
    );
  }

  void _onLoadMessages(LoadMessagesEvent event, Emitter<ChatState> emit) {
    // Cancel any existing subscription before starting a new one
    _messagesSubscription?.cancel();

    // 5. Use the correct use case and handle the stream
    _messagesSubscription = streamMessagesUseCase(StreamMessagesParams(chatId: event.chatId)).listen(
          (either) { // The use case returns Stream<Either<Failure, List<MessageEntity>>>
        either.fold(
              (failure) => add(ChatErrorEvent(message: _mapFailureToMessage(failure))),
              (messages) => add(MessagesUpdatedEvent(messages: messages)),
        );
      },
    );

    emit(MessagesLoading()); // Emit a loading state for messages
  }

  // 6. New method to handle the MessagesUpdatedEvent
  void _onMessagesUpdated(MessagesUpdatedEvent event, Emitter<ChatState> emit) {
    emit(MessagesLoaded(messages: event.messages));
  }

  // 7. New method to handle the ChatErrorEvent
  void _onChatError(ChatErrorEvent event, Emitter<ChatState> emit) {
    emit(ChatError(message: event.message));
  }

  // 8. New method to clean up the stream when needed
  void _onStopMessagesStream(StopMessagesStreamEvent event, Emitter<ChatState> emit) {
    _messagesSubscription?.cancel();
  }

  Future<void> _onSendMessage(SendMessageEvent event, Emitter<ChatState> emit) async {
    emit(MessageSending());
    final result = await sendMessageUseCase(SendMessageParams(message: event.message));
    result.fold(
          (failure) => emit(ChatError(message: _mapFailureToMessage(failure))),
          (_) => emit(MessageSent()),
    );
  }

  Future<void> _onCreateChat(CreateChatEvent event, Emitter<ChatState> emit) async {
    emit(ChatCreating());
    final result = await createChatUseCase(CreateChatParams(chat: event.chat));
    result.fold(
          (failure) => emit(ChatError(message: _mapFailureToMessage(failure))),
          (_) => emit(ChatCreated()),
    );
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel(); // Important: Cancel subscription when bloc is closed
    return super.close();
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return 'Server error: ${failure.message}';
      case NetworkFailure:
        return 'Network error: ${failure.message}';
      case CacheFailure:
        return 'Cache error: ${failure.message}';
      default:
        return 'An unexpected error occurred: ${failure.message}';
    }
  }
}