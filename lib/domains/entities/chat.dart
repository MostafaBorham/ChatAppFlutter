import 'package:chat_app/core/enums/message_react_status.dart';
import 'package:chat_app/core/enums/request_status.dart';
import 'package:equatable/equatable.dart';

class Chat extends Equatable {
  String id;
  List<ChatMessage> messages;

  Chat({
    required this.id,
    required this.messages,
  });

  Chat copyWith({String? newId, List<ChatMessage>? newMessages}) => Chat(
        id: newId ?? id,
        messages: newMessages ?? messages,
      );

  void modifyWith(
      {String? newId, List<ChatMessage>? newMessages}) {
    id=newId?? id;
    messages=newMessages ?? messages;
  }

  @override
  List<Object?> get props => [
        id,
        messages,
      ];
}

class ChatMessage extends Equatable {
  String ownerId;
  String message;
  MessageReactStatus reactStatus;
  RequestStatus messageStatus;

  ChatMessage({
    required this.ownerId,
    required this.message,
    this.reactStatus = MessageReactStatus.none,
    this.messageStatus = RequestStatus.loading,
  });

  ChatMessage copyWith({
    String? newOwnerId,
    String? newMessage,
    MessageReactStatus? newIsLiked,
    RequestStatus? newMessageStatus,
  }) =>
      ChatMessage(
        ownerId: newOwnerId ?? ownerId,
        message: newMessage ?? message,
        reactStatus: newIsLiked ?? reactStatus,
        messageStatus: newMessageStatus?? messageStatus,
      );

  @override
  List<Object?> get props => [
        ownerId,
        message,
        reactStatus,
    messageStatus,
      ];
}
