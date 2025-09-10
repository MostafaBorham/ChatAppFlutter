import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/core/enums/message_react_status.dart';
import 'package:chat_app/domains/entities/chat.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/message_box_options.dart';
import 'package:chat_app/ui/widgets/message_widget.dart';
import 'package:flutter/material.dart';

class ReceiverMessageBox extends StatelessWidget {
  const ReceiverMessageBox({
    super.key, required this.messageItem,
  });

  final ChatMessage messageItem;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppResponsive.currentWidth*0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          MessageWidget(message: messageItem.message,color: Theme.of(context).colorScheme.surface,borderRadius: BorderRadiusDirectional.only(bottomEnd: Radius.circular(8.s()),topEnd: Radius.circular(8.s()),bottomStart: Radius.circular(8.s()),),),
          const SizedBox(height: 12,),
          MessageBoxOptions(chatItem: messageItem,onLikeTap: () {
            ChatBloc.get(context).add(
                ChangeMessageReactStatusEvent(messageItem: messageItem, isLiked: MessageReactStatus.like));
          },onDisLikeTap: () {
            ChatBloc.get(context).add(
                ChangeMessageReactStatusEvent(messageItem: messageItem, isLiked: MessageReactStatus.disLike));
          })
        ],
      ),
    );
  }
}