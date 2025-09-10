part of 'notification_bloc.dart';

@immutable
abstract class NotificationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}
class NotificationInitial1 extends NotificationState {}

class WaitingSetUpAppByNotificationInfoState extends NotificationState {}

class NewNotificationState extends NotificationState {
  final String uid;
  final RemoteMessage? notificationInfo;

  NewNotificationState({this.notificationInfo,required this.uid});

  @override
  List<Object?> get props => [
    uid,
    notificationInfo,
  ];
}

class SuccessGetNotificationPermissionState extends NotificationState{
  final String successMessage;

  SuccessGetNotificationPermissionState({required this.successMessage});

  @override
  List<Object?> get props => [
    successMessage,
  ];
}
class FailGetNotificationPermissionState extends NotificationState{
  final String failMessage;

  FailGetNotificationPermissionState({required this.failMessage});

  @override
  List<Object?> get props => [
    failMessage,
  ];
}
class WaitingForGetNotificationState extends NotificationState{}
class SuccessInGetNotificationState extends NotificationState{}
class FailInGetNotificationState extends NotificationState{
  final String failMessage;

  FailInGetNotificationState({required this.failMessage});

  @override
  List<Object?> get props => [
    failMessage,
  ];
}