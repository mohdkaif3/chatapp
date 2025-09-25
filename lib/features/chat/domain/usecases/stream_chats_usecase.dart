import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/stream_usecase.dart';
import '../repositories/chat_repository.dart';
import '../entities/message_entity.dart';

class StreamMessagesUseCase implements StreamUseCase<List<MessageEntity>, StreamMessagesParams> {
  final ChatRepository repository;

  StreamMessagesUseCase(this.repository);

  @override
  Stream<Either<Failure, List<MessageEntity>>> call(StreamMessagesParams params) {
    // Return the stream directly from repository
    return repository.getMessages(params.chatId)
        .map((messages) => Right<Failure, List<MessageEntity>>(messages))
        .handleError((error) {
      return Left<Failure, List<MessageEntity>>(ServerFailure(error.toString()));
    });
  }
}

class StreamMessagesParams {
  final String chatId;

  StreamMessagesParams({required this.chatId});

  @override
  List<Object> get props => [chatId];
}