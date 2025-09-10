import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/enums/request_status.dart';
import 'package:chat_app/core/extensions/scroll_controller.dart';
import 'package:chat_app/ui/components/toasts.dart';
import 'package:chat_app/ui/widgets/receiver_message_box.dart';
import 'package:chat_app/ui/widgets/sender_message_box.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatMessagesList extends StatefulWidget {
  const ChatMessagesList({
    super.key, required this.scrollController,
  });

  final ScrollController scrollController ;
  @override
  State<ChatMessagesList> createState() => _ChatMessagesListState();
}

class _ChatMessagesListState extends State<ChatMessagesList> {


  @override
  void initState() {
    super.initState();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   widget.scrollController.jumpToListBottom();
    // });
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is FailChangeMessageReactStatusState) {
          showErrorToast(context: context, message: state.failMessage);
        }
        if (state is FailSendMessageState) {
          showErrorToast(context: context, message: state.failMessage);
        }
        if (state is WaitingSendMessageState) {
          print('current sending listener=${ChatBloc.get(context).isSendingNow}');
        }
      },
      builder: (context, state) {
        print('Current State=${state}');
        print(ChatBloc.get(context).isSendingNow);
        return ListView.separated(
            reverse: true,
            controller: widget.scrollController,
            itemBuilder: (context, index) {
              var messageItemsList = ChatBloc.get(context).chat!.messages.reversed.toList();
              var messageItem = messageItemsList[index];
              print('condition= ${ChatBloc.get(context).isSendingNow && messageItemsList.last==messageItem}');
              print('length= ${messageItemsList.length}');
              print('sending= ${ChatBloc.get(context).isSendingNow}');
              return messageItem.ownerId ==
                      UserBloc.get(context).currentUser!.id
                  ? Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SenderMessageBox(
                          chatItem: messageItem,
                          messageStatus: ChatBloc.get(context).isSendingNow && ChatBloc.get(context).chat?.messages.last== messageItem? RequestStatus.loading : RequestStatus.success,
                        ),
                      ))
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ReceiverMessageBox(
                          messageItem: messageItem,
                        ),
                      ));
            },
            separatorBuilder: (context, index) {
              return const SizedBox(
                height: 30,
              );
            },
            itemCount: ChatBloc.get(context).chat!.messages.length);
      },
    );
  }
}
