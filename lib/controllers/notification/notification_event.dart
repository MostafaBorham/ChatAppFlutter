part of 'notification_bloc.dart';

@immutable
abstract class NotificationEvent extends Equatable{
  @override
  List<Object?> get props => [];
}

class MyEvent extends NotificationEvent{
}

///هنظبط الهيكل بتاع ارسال الاشعار بما يتناسب مع تسمية الحدث
class SendNotificationToUserEvent extends NotificationEvent {
  final String userDeviceToken;
  final String title;
  final String body;
  final Map<String,dynamic> data;

  SendNotificationToUserEvent({
    required this.data,
    required this.userDeviceToken,
    required this.title,
    required this.body,
  });

  @override
  List<Object?> get props => [
    userDeviceToken,
    title,
    body,
    data,
  ];
}

class NotificationPermissionRequestEvent extends NotificationEvent {
}