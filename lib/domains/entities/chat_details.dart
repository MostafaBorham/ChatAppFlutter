import 'package:chat_app/domains/entities/user.dart';
import 'package:equatable/equatable.dart';

class ChatDetails extends Equatable {
  String? chatId;
  User? receiverUser;

  ChatDetails({
    this.chatId,
    this.receiverUser,
  });

  ChatDetails copyWith({String? newChatId, User? newReceiverUser}) =>
      ChatDetails(
        chatId: newChatId ?? chatId,
        receiverUser: newReceiverUser ?? receiverUser,
      );

  void modifyWith({String? newChatId, User? newReceiverUser}) {
    chatId = newChatId ?? chatId;
    receiverUser = newReceiverUser ?? receiverUser;
  }

  @override
  List<Object?> get props => [
        chatId,
        receiverUser,
      ];
}
