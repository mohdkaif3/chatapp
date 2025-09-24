import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';
import '../entities/user_entity.dart';

class VerifyOTPUseCase implements UseCase<UserEntity, VerifyOTPParams> {
  final AuthRepository repository;

  VerifyOTPUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(VerifyOTPParams params) async {
    return await repository.verifyOTP(params.verificationId, params.smsCode);
  }
}

class VerifyOTPParams {
  final String verificationId;
  final String smsCode;

  VerifyOTPParams({required this.verificationId, required this.smsCode});
}