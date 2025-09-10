import 'package:chat_app/domains/entities/chat.dart';
import 'package:chat_app/domains/models/chat_model.dart';

extension ChatModelExt on ChatModel {
  Chat toEntity() => Chat(
    id: id,
    messages: messages,
  );
}

extension ChatExt on Chat {
  ChatModel toModel() => ChatModel(
    id: id,
    messages: messages,
  );
}


extension ChatMessageModelExt on ChatMessageModel {
  ChatMessage toEntity() => ChatMessage(
        ownerId: ownerId,
        message: message,
        reactStatus: reactStatus,
    messageStatus: messageStatus,
      );
}

extension ChatMessageExt on ChatMessage {
  ChatMessageModel toModel() => ChatMessageModel(
    ownerId: ownerId,
    message: message,
    reactStatus: reactStatus,
    messageStatus: messageStatus,
  );
}
