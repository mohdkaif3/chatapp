part of 'phone_auth_bloc.dart';

abstract class PhoneAuthEvent extends Equatable {
  const PhoneAuthEvent();

  @override
  List<Object> get props => [];
}

class SendOTPEvent extends PhoneAuthEvent {
  final String phoneNumber;

  const SendOTPEvent({required this.phoneNumber});

  @override
  List<Object> get props => [phoneNumber];
}

class VerifyOTPEvent extends PhoneAuthEvent {
  final String verificationId;
  final String smsCode;

  const VerifyOTPEvent({required this.verificationId, required this.smsCode});

  @override
  List<Object> get props => [verificationId, smsCode];
}

class AuthSignOutEvent extends PhoneAuthEvent {}