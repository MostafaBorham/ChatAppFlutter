part of 'chat_bloc.dart';

@immutable
abstract class ChatEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetChatIdEvent extends ChatEvent {
  final local_user.User user;

  GetChatIdEvent({required this.user});

  @override
  List<Object?> get props => [
        user,
      ];
}

class SendMessageEvent extends ChatEvent {
  final String message;

  SendMessageEvent({required this.message});

  @override
  List<Object?> get props => [
        message,
      ];
}

class ListenToChatEvent extends ChatEvent {}

class ListenToCurrentReceiverUserUnreadMessagesEvent extends ChatEvent {}

class TestEvent extends ChatEvent {}

/*class GetCurrentChatIdFromNotificationInfoEvent extends ChatEvent {
  final RemoteMessage notificationInfo;

  GetCurrentChatIdFromNotificationInfoEvent({required this.notificationInfo});

  @override
  List<Object?> get props => [
        notificationInfo,
      ];
}*/

/*class SetUpChatDetailsDataByNotificationInfoEvent extends ChatEvent {
  final RemoteMessage? notificationInfo;

  SetUpChatDetailsDataByNotificationInfoEvent({
    required this.notificationInfo,
  });

  @override
  List<Object?> get props => [
        notificationInfo,
      ];
}*/

class ChangeMessageReactStatusEvent extends ChatEvent {
  final ChatMessage messageItem;
  final MessageReactStatus isLiked;

  ChangeMessageReactStatusEvent(
      {required this.isLiked, required this.messageItem});

  @override
  List<Object?> get props => [
        messageItem,
        isLiked,
      ];
}

class CheckChatScrollControllerStatusEvent extends ChatEvent {
  final ScrollController controller;

  CheckChatScrollControllerStatusEvent({
    required this.controller,
  });

  @override
  List<Object?> get props => [
        controller,
      ];
}

class AnimateToChatListBottomEvent extends ChatEvent {
  final ScrollController controller;

  AnimateToChatListBottomEvent({
    required this.controller,
  });

  @override
  List<Object?> get props => [
        controller,
      ];
}

/*class SaveChatInputMessageEvent extends ChatEvent{
  final String message;


  SaveChatInputMessageEvent({required this.message,});

  @override
  List<Object?> get props => [
    message,
  ];
}*/

// class GetChatInputMessageEvent extends ChatEvent{}
class ClearUnreadMessageCounterEvent extends ChatEvent {
  final String receiverUserId;

  ClearUnreadMessageCounterEvent({
    required this.receiverUserId,
  });

  @override
  List<Object?> get props => [
        receiverUserId,
      ];
}