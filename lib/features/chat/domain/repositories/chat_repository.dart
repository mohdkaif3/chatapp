import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/message_entity.dart';
import '../entities/chat_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, List<ChatEntity>>> getChats(String userId);
  Stream<List<MessageEntity>> getMessages(String chatId); // This should be Stream
  Future<Either<Failure, void>> sendMessage(MessageEntity message);
  Future<Either<Failure, void>> createChat(ChatEntity chat);
}