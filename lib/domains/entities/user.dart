import 'package:chat_app/ui/resources/app_images.dart';
import 'package:equatable/equatable.dart';

class User extends Equatable {
  String? id;
  String? name;
  String? email;
  String? password;
  String image;
  bool isOnline;
  List<String>? devicesTokens;

  User({
    this.id,
    this.name,
    this.email,
    this.devicesTokens,
    this.password,
    this.image = AppImages.notImageFoundPlaceholder,
    required this.isOnline,
  });

  User copyWith({
    String? newId,
    String? newName,
    String? newEmail,
    String? newPassword,
    String? newImage,
    bool? newIsOnline,
    List<String>? newDevicesTokens,
  }) =>
      User(
        id: newId ?? id,
        name: newName ?? name,
        email: newEmail ?? email,
        password: newPassword ?? password,
        image: newImage ?? image,
        isOnline: newIsOnline ?? isOnline,
        devicesTokens: newDevicesTokens ?? devicesTokens,
      );

  void update({
    String? newId,
    String? newName,
    String? newEmail,
    String? newPassword,
    String? newImage,
    bool? newIsOnline,
    List<String>? newDevicesTokens,
  }) {
    id = newId ?? id;
    name = newName ?? name;
    email = newEmail ?? email;
    password = newPassword ?? password;
    image = newImage ?? image;
    isOnline = newIsOnline ?? isOnline;
    devicesTokens = newDevicesTokens ?? devicesTokens;
  }

  void updateAll({required User newUser}) {
    update(
      newPassword: newUser.password,
      newEmail: newUser.email,
      newName: newUser.name,
      newId: newUser.id,
      newDevicesTokens: newUser.devicesTokens,
      newImage: newUser.image,
      newIsOnline: newUser.isOnline,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        password,
        devicesTokens,
        image,
      ];
}
