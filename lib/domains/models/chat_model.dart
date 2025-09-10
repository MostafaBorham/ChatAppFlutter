import 'package:chat_app/core/enums/request_status.dart';
import 'package:chat_app/core/extensions/answer_status.dart';
import 'package:chat_app/core/extensions/request_status.dart';
import 'package:chat_app/domains/entities/chat.dart';
import 'package:chat_app/domains/mappers/chat_mapper.dart';

class ChatModel extends Chat {
  ChatModel({
    required super.id,
    required super.messages,
  });

  factory ChatModel.fromJson(Map<String,dynamic> json) => ChatModel(
        id: json['id'],
        messages: json['messages']
            .map<ChatMessage>(
              (message) {
                final model=ChatMessageModel.fromJson(message);
                return model.toEntity();
              },
            )
            .toList(),
      );

  Map<String,dynamic> toJson()=>{
    'id' : id,
    'messages' : messages.map<Map>((message) {
      return message.toModel().toJson();
    },).toList(),
  };
}

class ChatMessageModel extends ChatMessage {
  ChatMessageModel({
    required super.ownerId,
    required super.message,
    required super.reactStatus,
    super.messageStatus,
  });

  factory ChatMessageModel.fromJson(Map json) =>
      ChatMessageModel(
        ownerId: json['ownerId'],
        message: json['message'],
        reactStatus: (json['reactStatus'] as String).getReactStatue(),
        messageStatus: RequestStatusExt.fromString((json['messageStatus']??RequestStatus.success.name)),
      );

  Map toJson()=>{
    'ownerId' : ownerId,
    'message' : message,
    'reactStatus' : reactStatus.name,
    'requestStatus' : messageStatus.name,
  };
}
