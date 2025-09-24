import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, String>> sendOTP(String phoneNumber);
  Future<Either<Failure, UserEntity>> verifyOTP(String verificationId, String smsCode);
  Future<Either<Failure, void>> signOut();
}