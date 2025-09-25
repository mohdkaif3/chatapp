import 'package:dartz/dartz.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/error_handler.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final ErrorHandler errorHandler;

  ChatRepositoryImpl({
    required this.remoteDataSource,
    required this.errorHandler,
  });

  @override
  Future<Either<Failure, List<ChatEntity>>> getChats(String userId) async {
    try {
      // Convert stream to future by getting the first emission
      final chats = await remoteDataSource.getChats(userId).first;
      return Right(chats);
    } catch (e) {
      return Left(errorHandler.handleError(e));
    }
  }

  @override
  Stream<List<MessageEntity>> getMessages(String chatId) {
    return remoteDataSource.getMessages(chatId).handleError((error) {
      throw errorHandler.handleError(error);
    });
  }

  @override
  Future<Either<Failure, void>> sendMessage(MessageEntity message) async {
    try {
      await remoteDataSource.sendMessage(message);
      return const Right(null);
    } catch (e) {
      return Left(errorHandler.handleError(e));
    }
  }


  @override
  Future<Either<Failure, void>> createChat(ChatEntity chat) async {
    try {
      await remoteDataSource.createChat(chat);
      return const Right(null);
    } catch (e) {
      return Left(errorHandler.handleError(e));
    }
  }
}