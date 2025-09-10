import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/core/constants/app_constants.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/domains/entities/user.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:chat_app/ui/widgets/chat_send_icon.dart';
import 'package:chat_app/ui/widgets/chat_user_status.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:chat_app/ui/widgets/flexible_circle_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../resources/app_images.dart';

class ChatsListItem extends StatelessWidget {
  const ChatsListItem({
    super.key,
    required this.user, required this.unreadMessagesCount,
  });

  final User user;
  final int unreadMessagesCount;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onPrimaryFixedVariant,
        borderRadius: BorderRadius.circular(10.s()),
        border: Border.all(
          width: 2,
          color: Theme.of(context).colorScheme.surface,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimaryContainer, // Shadow color with opacity
            spreadRadius: 0, // Spread radius
            blurRadius: 4,   // Blur radius
            offset: Offset.zero, // Offset in the x and y direction
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 25.s(),
            backgroundColor: Theme.of(context).colorScheme.surface,
            backgroundImage: NetworkImage(user.image),
          ),
          const SizedBox(
            width: 8,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AutoSizeText(
                user.name??AppConstants.anonymousName,
                maxLines: 1,
                style: AppStyles.getExtraBoldStyle(
                    color: Theme.of(context).colorScheme.onPrimaryFixed,
                    fontSize: 15.s()),
              ),
              const SizedBox(
                height: 5,
              ),
              Row(
                children: [
                  ChatUserStatus(
                      label: user.isOnline? AppStrings.online : AppStrings.offline,
                      icon: CircleAvatar(
                        backgroundColor: user.isOnline? Theme.of(context).colorScheme.surface : Theme.of(context).colorScheme.onPrimaryContainer,
                        radius: 3,
                      )),
                  SizedBox(width: 20,),
                  if(unreadMessagesCount>0) FlexibleCircleAvatar(
                    radius: 15.s(),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    child: AutoSizeText(_designUnreadMessageCountText(unreadMessagesCount),style: AppStyles.getBoldStyle(
                        color: Theme.of(context).colorScheme.onPrimaryFixed
                    ),),
                  ),
                ],
              )
            ],
          ),
          const Spacer(),
          BlocBuilder<ChatBloc, ChatState>(
            buildWhen: (previous, current) {
              if(current is LoadingChatIdState){
                return current.chatUserId==user.id;
              }
              return current!=previous;
            },
            builder: (context, state) {
              return state is LoadingChatIdState? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: CircularLoader(color: Theme.of(context).colorScheme.surface,),
              ) : const ChatSendIcon();
            },
          )
        ],
      ),
    );
  }

  String _designUnreadMessageCountText(int count) {
    if(count<100){
      return count.toString();
    }
    else{
      return '99+';
    }
  }
}
