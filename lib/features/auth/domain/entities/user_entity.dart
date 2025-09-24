class UserEntity {
  final String id;
  final String? phoneNumber;

  UserEntity({required this.id, this.phoneNumber});

  @override
  List<Object?> get props => [id, phoneNumber];
}