import 'package:chat_app/domains/entities/user.dart';
import 'package:chat_app/domains/models/user_model.dart';

extension UserModelExt on UserModel {
  User toEntity() => User(
    id: id,
    name: name,
    email: email,
    password: password,
    image: image,
    isOnline: isOnline,
    devicesTokens: devicesTokens,
  );
}

extension UserExt on User {
  UserModel toModel() => UserModel(
    id: id,
    name: name,
    email: email,
    password: password,
    isOnline: isOnline,
    image: image,
    devicesTokens: devicesTokens,
  );
}
