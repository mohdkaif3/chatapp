import 'package:firebase_core/firebase_core.dart'; // For FirebaseException
import 'package:firebase_auth/firebase_auth.dart';
import 'exceptions.dart';
import 'failures.dart';

class ErrorHandler {
  Failure handleError(dynamic error) {
    if (error is AppException) {
      return _mapExceptionToFailure(error);
    } else if (error is FirebaseAuthException) {
      return AuthFailure(_getFirebaseAuthErrorMessage(error));
    } else if (error is FirebaseException) {
      return ServerFailure(_getFirebaseErrorMessage(error));
    } else {
      return ServerFailure('An unexpected error occurred: $error');
    }
  }

  Failure _mapExceptionToFailure(AppException exception) {
    if (exception is ServerException) {
      return ServerFailure(exception.message);
    } else if (exception is CacheException) {
      return CacheFailure(exception.message);
    } else if (exception is NetworkException) {
      return NetworkFailure(exception.message);
    } else if (exception is ValidationException) {
      return ValidationFailure(exception.message);
    } else if (exception is AuthException) {
      return AuthFailure(exception.message);
    } else {
      return ServerFailure(exception.message);
    }
  }

  String _getFirebaseAuthErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-phone-number':
        return 'The provided phone number is invalid.';
      case 'invalid-verification-code':
        return 'The verification code is invalid.';
      case 'quota-exceeded':
        return 'The SMS quota for this project has been exceeded.';
      case 'user-disabled':
        return 'This user has been disabled.';
      case 'user-not-found':
        return 'No user found for this phone number.';
      case 'operation-not-allowed':
        return 'Phone authentication is not enabled for this project.';
      default:
        return 'Authentication failed: ${error.message}';
    }
  }

  String _getFirebaseErrorMessage(FirebaseException error) {
    return 'Firebase error: ${error.message}';
  }
}