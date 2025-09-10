import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/ui/resources/app_images.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:chat_app/ui/widgets/chat_details_back_label_btn.dart';
import 'package:flutter/material.dart';

class ChatDetailsHeader extends StatelessWidget {
  ChatDetailsHeader({
    super.key,
  });
  late UserBloc _userBloc;

  @override
  Widget build(BuildContext context) {
    _userBloc= UserBloc.get(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            if(Navigator.canPop(context)){
              Navigator.pop(context);
            }
            else{
              Navigator.pushReplacementNamed(context, AppRoutes.chatsScreen);
            }
          },
          child: const ChatDetailsBackLabelBtn(),
        ),
        AutoSizeText(
          ChatBloc.get(context).chatPartner?.name??'',
          style: AppStyles.getExtraBoldStyle(
            color: Theme.of(context).colorScheme.onPrimaryFixed,
            fontSize: 20.s(),
          ),
        ),
        CircleAvatar(
          radius: 20.s(),
          backgroundColor: Theme.of(context).colorScheme.surface,
          backgroundImage: NetworkImage(ChatBloc.get(context).chatPartner?.image??AppImages.notImageFoundPlaceholder),
        )
        // AppLogo(
        //   logoH: 30.s(),
        //   logoW: 30.s(),
        // )
      ],
    );
  }
}
