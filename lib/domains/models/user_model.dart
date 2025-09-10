import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/domains/entities/user.dart';

class UserModel extends User {
  UserModel({
    required super.id,
    super.name,
    super.email,
    super.password,
    super.devicesTokens,
    required super.image,
    required super.isOnline,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    password: json['password'],
    image: json['image'],
    isOnline: json[AppKeys.isOnlineKey] ?? false,
    devicesTokens: json[AppKeys.devicesTokensKey].map<String>((token) => token.toString(),).toList(),
  );

  Map<String,dynamic> toJson()=>{
    'id' : id,
    'name' : name,
    'email' : email,
    'password' : password,
    'image' : image,
    AppKeys.isOnlineKey : isOnline,
    AppKeys.devicesTokensKey : devicesTokens,
  };
}
