import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SendOTPUseCase implements UseCase<String, SendOTPParams> {
  final AuthRepository repository;

  SendOTPUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(SendOTPParams params) async {
    return await repository.sendOTP(params.phoneNumber);
  }
}

class SendOTPParams {
  final String phoneNumber;

  SendOTPParams({required this.phoneNumber});
}