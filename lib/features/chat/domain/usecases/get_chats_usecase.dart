import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/chat_repository.dart';
import '../entities/chat_entity.dart';

class GetChatsUseCase implements UseCase<List<ChatEntity>, GetChatsParams> {
  final ChatRepository repository;

  GetChatsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ChatEntity>>> call(GetChatsParams params) async {
    return await repository.getChats(params.userId);
  }
}

class GetChatsParams {
  final String userId;

  GetChatsParams({required this.userId});

  @override
  List<Object> get props => [userId];
}