import 'package:chat_app/core/enums/notifications_status.dart';
import 'package:chat_app/core/enums/notifications_types.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class RemoteFirebaseNotification extends Equatable {
  RemoteMessage? info;
  NotificationsTypes type;
  NotificationsStatus status;

  RemoteFirebaseNotification({
    this.info,
    this.type = NotificationsTypes.none,
    this.status = NotificationsStatus.none,
  });

  RemoteFirebaseNotification copyWith({
    RemoteMessage? newInfo,
    NotificationsTypes? newType,
    NotificationsStatus? newStatus,
  }) =>
      RemoteFirebaseNotification(
        info: newInfo ?? info,
        type: newType ?? type,
        status: newStatus ?? status,
      );

  void update({
    RemoteMessage? newInfo,
    NotificationsTypes? newType,
    NotificationsStatus? newStatus,
  }) {
    info = newInfo ?? info;
    type = newType ?? type;
    status = newStatus ?? status;
  }

  void updateAll({required RemoteFirebaseNotification newRemoteFirebaseNotification}) {
    update(
      newInfo: newRemoteFirebaseNotification.info,
      newType: newRemoteFirebaseNotification.type,
      newStatus: newRemoteFirebaseNotification.status,
    );
  }

  @override
  List<Object?> get props => [
    info,
    type,
    status,
  ];
}