part of 'phone_auth_bloc.dart';

abstract class PhoneAuthState extends Equatable {
  const PhoneAuthState();

  @override
  List<Object> get props => [];
}

class PhoneAuthInitial extends PhoneAuthState {}

class PhoneAuthLoading extends PhoneAuthState {}

class OTPSentState extends PhoneAuthState {
  final String verificationId;

  const OTPSentState({required this.verificationId});

  @override
  List<Object> get props => [verificationId];
}

class PhoneAuthVerified extends PhoneAuthState {
  final UserEntity user;

  const PhoneAuthVerified({required this.user});

  @override
  List<Object> get props => [user];
}

class PhoneAuthError extends PhoneAuthState {
  final String message;

  const PhoneAuthError({required this.message});

  @override
  List<Object> get props => [message];
}

class PhoneAuthSignedOut extends PhoneAuthState {}