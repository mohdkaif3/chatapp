import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/chat_repository.dart';
import '../entities/chat_entity.dart';

class CreateChatUseCase implements UseCase<void, CreateChatParams> {
  final ChatRepository repository;

  CreateChatUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(CreateChatParams params) async {
    return await repository.createChat(params.chat);
  }
}

class CreateChatParams {
  final ChatEntity chat;

  CreateChatParams({required this.chat});

  @override
  List<Object> get props => [chat];
}