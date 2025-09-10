import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:flutter/material.dart';

class CircularScrollBottomArrowBtn extends StatelessWidget {
  CircularScrollBottomArrowBtn({super.key, required this.scrollController});
  late ChatBloc _chatBloc;
  final ScrollController scrollController;
  @override
  Widget build(BuildContext context) {
    _chatBloc= ChatBloc.get(context);
    return GestureDetector(
        onTap: () {
          _chatBloc.add(AnimateToChatListBottomEvent(
              controller: scrollController));
        },
        child: CircleAvatar(
          radius: 20.s(),
          backgroundColor:
          Theme.of(context).colorScheme.onPrimaryFixed,
          child: Icon(
            Icons.arrow_downward,
            color: Theme.of(context).colorScheme.surface,
          ),
        ));
  }
}
