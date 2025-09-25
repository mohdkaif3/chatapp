import 'package:equatable/equatable.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/chat_entity.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object> get props => [];
}

class LoadChatsEvent extends ChatEvent {
  final String userId;

  const LoadChatsEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}

class LoadMessagesEvent extends ChatEvent {
  final String chatId;

  const LoadMessagesEvent({required this.chatId});

  @override
  List<Object> get props => [chatId];
}

class SendMessageEvent extends ChatEvent {
  final MessageEntity message;

  const SendMessageEvent({required this.message});

  @override
  List<Object> get props => [message];
}

// Add these to your existing ChatEvent classes in chat_event.dart
class MessagesUpdatedEvent extends ChatEvent {
  final List<MessageEntity> messages;
  const MessagesUpdatedEvent({required this.messages});
  @override
  List<Object> get props => [messages];
}

class ChatErrorEvent extends ChatEvent {
  final String message;
  const ChatErrorEvent({required this.message});
  @override
  List<Object> get props => [message];
}

class StopMessagesStreamEvent extends ChatEvent {
  @override
  List<Object> get props => [];
}

// events/chat_events.dart
class CreateChatEvent extends ChatEvent {
  final ChatEntity chat; // ✅ Property is defined here

  const CreateChatEvent({required this.chat});

  @override
  List<Object> get props => [chat];
}
