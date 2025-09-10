import 'dart:async';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/enums/notifications_status.dart';
import 'package:chat_app/core/extensions/notifications_types.dart';
import 'package:chat_app/domains/entities/remote_firebase_notification.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/data/network/repo.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  ///Variables
  static StreamSubscription<RemoteMessage?>?
      _notificationListenerInCaseOpenAppInBackground;
  int x=0;
  static StreamSubscription<RemoteMessage?>? _notificationListenerInForeground;
  static RemoteFirebaseNotification? _currentRemoteNotification;
  static final StreamController<RemoteFirebaseNotification?>
      remoteNotificationStreamController =
      StreamController<RemoteFirebaseNotification?>.broadcast();
/*  static final ValueNotifier<RemoteFirebaseNotification?> remoteNotification =
      ValueNotifier(null);*/

  ///Constructors
  static NotificationBloc get(BuildContext context) =>
      BlocProvider.of<NotificationBloc>(context);
  NotificationBloc() : super(NotificationInitial()) {
    on<SendNotificationToUserEvent>(_sendNotification);
    on<NotificationPermissionRequestEvent>(_notificationPermissionRequest);
  }

  @override
  Future<void> close() async {
    await remoteNotificationStreamController.close();
    await removeNotificationStreamListenerWhenOpenAppInBackgroundMode();
    await removeNotificationStreamListenerInForegroundMode();
    return super
        .close(); // Ensures the core `Bloc` resources are properly closed
  }

  void setX(int newX){
    x=newX;
    emit(NotificationInitial1());
  }
  ///Variables Main Methods
  static void clearCurrentRemoteNotification() {
    _currentRemoteNotification = null;
  }

  static void setCurrentRemoteNotification(
      {required RemoteFirebaseNotification newRemoteNotification}) {
    _currentRemoteNotification = newRemoteNotification;
  }


  static RemoteFirebaseNotification? get currentRemoteNotification =>
      _currentRemoteNotification;

  static void addRemoteNotificationToStream(
      {RemoteFirebaseNotification? newRemoteNotification}) {
    remoteNotificationStreamController.sink.add(newRemoteNotification);
  }

  ///Events CallBacks

  FutureOr<void> _sendNotification(SendNotificationToUserEvent event,
      Emitter<NotificationState> emit) async {
    debugPrint('start notify');
    final result = await NetworkRepo.sendSingleNotification(
        messageTitle: event.title,
        messageBody: event.body,
        data: event.data,
        token: event.userDeviceToken);
    result.fold(
      (l) {
        debugPrint('Notify fail=${l.message}');
      },
      (r) {
        debugPrint('Notify success');
      },
    );
  }

  FutureOr<void> _notificationPermissionRequest(
      NotificationPermissionRequestEvent event,
      Emitter<NotificationState> emit) async {
    final result = await NetworkRepo.askUserToEnableNotification();
    result.fold(
      (failure) {
        emit(FailGetNotificationPermissionState(failMessage: failure.message));
      },
      (message) {
        emit(SuccessGetNotificationPermissionState(successMessage: message));
      },
    );
  }

  ///Streams & Listeners Methods

  static void addNotificationStreamListenerWhenOpenAppInBackgroundMode() {
    _notificationListenerInCaseOpenAppInBackground =
        NetworkRepo.getNotificationStreamInBackgroundModeWhenOpenApp().listen(_actionWhenGetNotificationAfterOpenAppInBackground);
  }

  Future removeNotificationStreamListenerWhenOpenAppInBackgroundMode() async {
    return await _notificationListenerInCaseOpenAppInBackground?.cancel();
  }

  static void _actionWhenGetNotificationAfterOpenAppInBackground(RemoteMessage? notificationInfo) {
    debugPrint('start open app');
    if (notificationInfo != null) {
      debugPrint('In Open Back');
      final notificationId = notificationInfo.data[AppKeys.messageIdKey];
      final notificationType =
      NotificationsTypesExt.fromString(notificationId ?? '');
      final newRemoteNotification = RemoteFirebaseNotification(
          info: notificationInfo,
          status: NotificationsStatus.openAppInBackground,
          type: notificationType);
      setCurrentRemoteNotification(
          newRemoteNotification: newRemoteNotification);
      addRemoteNotificationToStream(
          newRemoteNotification: newRemoteNotification);
    } else {
      clearCurrentRemoteNotification();
      addRemoteNotificationToStream();
    }
  }

  static void addNotificationStreamListenerInForegroundMode() {
    _notificationListenerInForeground =
        NetworkRepo.getNotificationStreamInForegroundMode().listen(
      (notificationInfo) {
        if (notificationInfo != null) {
          debugPrint('In Fore=${notificationInfo.data}');
          final notificationId = notificationInfo.data[AppKeys.messageIdKey];
          final notificationType =
              NotificationsTypesExt.fromString(notificationId ?? '');
          final newRemoteNotification = RemoteFirebaseNotification(
              info: notificationInfo,
              status: NotificationsStatus.appInForeground,
              type: notificationType);
          setCurrentRemoteNotification(
              newRemoteNotification: newRemoteNotification);
          addRemoteNotificationToStream(
              newRemoteNotification: newRemoteNotification);
        } else {
          clearCurrentRemoteNotification();
          addRemoteNotificationToStream();
        }
      },
    );
  }

  Future removeNotificationStreamListenerInForegroundMode() async {
    return await _notificationListenerInForeground?.cancel();
  }

  ///Static Methods

  static bool isCurrentRemoteNotificationAvail() {
    print('current notification=$_currentRemoteNotification}');
    return _currentRemoteNotification != null;
  }

  static void getNotificationInBackgroundMode(
      {required BackgroundMessageHandler notificationListenerAction}) {
    NetworkRepo.addActionWhenReceiveNotificationInBackgroundOrTerminateMode(
        action: notificationListenerAction);
  }

  static Future<void> getNotificationWhenOpenAppInTerminateMode() async {
    final result =
        await NetworkRepo.getNotificationInTerminateModeWhenOpenApp();
    result.fold(
      (failure) {
        clearCurrentRemoteNotification();
        addRemoteNotificationToStream();
      },
      (notificationInfo) {
        final notificationId = notificationInfo.data[AppKeys.messageIdKey];
        final notificationType =
            NotificationsTypesExt.fromString(notificationId ?? '');
        final newRemoteNotification = RemoteFirebaseNotification(
            info: notificationInfo,
            status: NotificationsStatus.openAppInTerminated,
            type: notificationType);
        setCurrentRemoteNotification(
            newRemoteNotification: newRemoteNotification);
        addRemoteNotificationToStream(
            newRemoteNotification: newRemoteNotification);
      },
    );
  }

  static Future<void> backgroundNotificationAction(
      RemoteMessage? notificationInfo) async {
    if (notificationInfo != null) {
      debugPrint('In Back');
      final notificationId = notificationInfo.data[AppKeys.messageIdKey];
      final notificationType =
          NotificationsTypesExt.fromString(notificationId ?? '');
      final newRemoteNotification = RemoteFirebaseNotification(
          info: notificationInfo,
          status: NotificationsStatus.appInBackground,
          type: notificationType);
      debugPrint('notification=$newRemoteNotification');
      setCurrentRemoteNotification(
          newRemoteNotification: newRemoteNotification);
      addRemoteNotificationToStream(
          newRemoteNotification: newRemoteNotification);
    } else {
      clearCurrentRemoteNotification();
      addRemoteNotificationToStream();
    }
  }
}
