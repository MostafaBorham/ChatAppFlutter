import 'package:chat_app/core/enums/request_status.dart';
import 'package:chat_app/domains/entities/chat.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:chat_app/ui/widgets/message_box_options.dart';
import 'package:chat_app/ui/widgets/message_widget.dart';
import 'package:flutter/material.dart';

class SenderMessageBox extends StatefulWidget {
  const SenderMessageBox({
    super.key, required this.chatItem, required this.messageStatus,
  });

  final ChatMessage chatItem;
  final RequestStatus messageStatus;

  @override
  State<SenderMessageBox> createState() => _SenderMessageBoxState();
}

class _SenderMessageBoxState extends State<SenderMessageBox> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppResponsive.currentWidth*0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          MessageWidget(message: widget.chatItem.message,color: Theme.of(context).colorScheme.onSecondary,borderRadius: BorderRadiusDirectional.only(bottomEnd: Radius.circular(8.s()),topStart: Radius.circular(8.s()),bottomStart: Radius.circular(8.s()),),),
          const SizedBox(height: 12,),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MessageBoxOptions(chatItem: widget.chatItem,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: _buildMessageStatusUi(),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMessageStatusUi() {
    switch(widget.messageStatus){
      case RequestStatus.loading:
        return CircularLoader(color: Theme.of(context).colorScheme.surface,size: 15.s(),);
      case RequestStatus.success:
        return Icon(Icons.check_circle_rounded,color: Theme.of(context).colorScheme.surface,size: 15.s(),);
      case RequestStatus.error:
        return Icon(Icons.error_outlined,color: Theme.of(context).colorScheme.error,size: 15.s(),);
      default:
        return const SizedBox.shrink();
    }
  }
}