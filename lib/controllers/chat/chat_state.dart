part of 'chat_bloc.dart';

@immutable
abstract class ChatState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

/// Get Chat Details States
class LoadingChatIdState extends ChatState {
  final String chatUserId;

  LoadingChatIdState({required this.chatUserId});

  @override
  List<Object?> get props => [
        chatUserId,
      ];
}

class FailGetChatIdState extends ChatState {
  final String failMessage;

  FailGetChatIdState({required this.failMessage});

  @override
  List<Object?> get props => [
        failMessage,
      ];
}

class SuccessGetChatIdState extends ChatState {
  final String chatId;
  final String stateId;

  /// used for if restate same state

  SuccessGetChatIdState({required this.chatId, required this.stateId});

  @override
  List<Object?> get props => [
        chatId,
        stateId,
      ];
}

/// Send Message States
class WaitingSendMessageState extends ChatState {}

class FailSendMessageState extends ChatState {
  final String failMessage;

  FailSendMessageState({required this.failMessage});

  @override
  List<Object?> get props => [
        failMessage,
      ];
}

class SuccessSendMessageState extends ChatState {}

/// ChangeMessageReactStatus States
class WaitingChangeMessageReactStatusState extends ChatState {}

class FailChangeMessageReactStatusState extends ChatState {
  final String failMessage;

  FailChangeMessageReactStatusState({required this.failMessage});

  @override
  List<Object?> get props => [
        failMessage,
      ];
}

class SuccessChangeMessageReactStatusState extends ChatState {}

class FinishCheckChatScrollControllerState extends ChatState {
  final String uid;

  /// لازمته عشان لو حصل emit لstate مرتين ورا بعض فمش بيحصل rebuild وبالتالى uid هيساعدنا ف حل المشكلة دى

  FinishCheckChatScrollControllerState({required this.uid});

  @override
  List<Object?> get props => [
        uid,
      ];
}

class UpdateChatState extends ChatState {
  final String uid;

  /// لازمته عشان لو حصل emit لstate مرتين ورا بعض فمش بيحصل rebuild وبالتالى uid هيساعدنا ف حل المشكلة دى

  UpdateChatState({required this.uid});

  @override
  List<Object?> get props => [
        uid,
      ];
}

class TestState extends ChatState {
  final String testData;

  TestState({required this.testData});

  @override
  List<Object?> get props => [
        testData,
      ];
}

class NavigateToChatDetailsState extends ChatState {
  final String chatId;

  NavigateToChatDetailsState({
    required this.chatId,
  });

  @override
  List<Object?> get props => [
        chatId,
      ];
}

class UnreadMessagesChangedState extends ChatState {}
class AllUnreadMessagesChangedState extends ChatState {
  final String uid;

  AllUnreadMessagesChangedState({required this.uid});

  @override
  List<Object?> get props => [
    uid,
  ];
}
class WaitingToInitChatDetailsState extends ChatState {}
class SuccessInUpdateChatParamsWhenReceiveNewMessageNotificationState extends ChatState {
  final String newChatId;

  SuccessInUpdateChatParamsWhenReceiveNewMessageNotificationState({required this.newChatId});

  @override
  List<Object?> get props => [
    newChatId,
  ];
}
class FailInUpdateChatParamsWhenReceiveNewMessageNotificationState extends ChatState {
  final String failMessage;

  FailInUpdateChatParamsWhenReceiveNewMessageNotificationState({required this.failMessage});

  @override
  List<Object?> get props => [
    failMessage,
  ];
}
