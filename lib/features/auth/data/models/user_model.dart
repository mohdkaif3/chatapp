import '../../domain/entities/user_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserModel extends UserEntity {
  UserModel({required String id, String? phoneNumber})
      : super(id: id, phoneNumber: phoneNumber);

  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      id: user.uid,
      phoneNumber: user.phoneNumber,
    );
  }
}