part of 'user_bloc.dart';

@immutable
abstract class UserEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetAllUsersEvent extends UserEvent {}

/*
class GetCurrentUserEvent extends UserEvent {}

class ClearCurrentUserEvent extends UserEvent {}
*/
class SaveCurrentUserInfoLocallyEvent extends UserEvent{
  final user.User currentUser;

  SaveCurrentUserInfoLocallyEvent({
    required this.currentUser,
  });
}

class RemoveCurrentUserInfoLocallyEvent extends UserEvent{
}
/*class ListenToCurrentUserAccountDevicesTokensEvent extends UserEvent {}*/
/*class UpdateCurrentReceiverUserFromNotificationInfoEvent extends UserEvent{
  final Map<String,dynamic> userInfoMap;

  UpdateCurrentReceiverUserFromNotificationInfoEvent({required this.userInfoMap});

  @override
  List<Object?> get props => [
    userInfoMap,
  ];
}*/

class PickUserProfileImageEvent extends UserEvent {
  final ImageSource source;

  PickUserProfileImageEvent({
    required this.source,
  });
}

class UploadAndSaveUserProfileImageEvent extends UserEvent {
  final String imageUrl;

  UploadAndSaveUserProfileImageEvent({
    required this.imageUrl,
  });
}

class ChangeCurrentUserConnectionStatusEvent extends UserEvent {
  final bool isOnline;

  ChangeCurrentUserConnectionStatusEvent({
    required this.isOnline,
  });
}