import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../../../core/errors/failures.dart';

part 'phone_auth_event.dart';
part 'phone_auth_state.dart';

class PhoneAuthBloc extends Bloc<PhoneAuthEvent, PhoneAuthState> {
  final SendOTPUseCase sendOTPUseCase;
  final VerifyOTPUseCase verifyOTPUseCase;

  PhoneAuthBloc({
    required this.sendOTPUseCase,
    required this.verifyOTPUseCase,
  }) : super(PhoneAuthInitial()) {
    on<SendOTPEvent>(_onSendOTP);
    on<VerifyOTPEvent>(_onVerifyOTP);
    on<AuthSignOutEvent>(_onSignOut);
  }

  void _onSendOTP(SendOTPEvent event, Emitter<PhoneAuthState> emit) async {
    emit(PhoneAuthLoading());

    final result = await sendOTPUseCase(SendOTPParams(phoneNumber: event.phoneNumber));

    result.fold(
          (failure) => emit(PhoneAuthError(message: _mapFailureToMessage(failure))),
          (verificationId) => emit(OTPSentState(verificationId: verificationId)),
    );
  }

  void _onVerifyOTP(VerifyOTPEvent event, Emitter<PhoneAuthState> emit) async {
    emit(PhoneAuthLoading());

    final result = await verifyOTPUseCase(VerifyOTPParams(
      verificationId: event.verificationId,
      smsCode: event.smsCode,
    ));

    result.fold(
          (failure) => emit(PhoneAuthError(message: _mapFailureToMessage(failure))),
          (user) => emit(PhoneAuthVerified(user: user)),
    );
  }

  void _onSignOut(AuthSignOutEvent event, Emitter<PhoneAuthState> emit) async {
    emit(PhoneAuthSignedOut());
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return 'Server error: ${(failure as ServerFailure).message}';
      default:
        return 'An unexpected error occurred';
    }
  }
}