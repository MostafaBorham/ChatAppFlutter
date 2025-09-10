import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/dots_loading.dart';
import 'package:flutter/material.dart';

class ChatTypingBox extends StatelessWidget {
  const ChatTypingBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 61.w(),
      height: 43.w(),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface,
        borderRadius: BorderRadiusDirectional.only(
          bottomEnd: Radius.circular(8.s()),
          topStart: Radius.circular(8.s()),
          topEnd: Radius.circular(8.s()),
        ),
      ),
      child: DotsLoading(
        dotsCount: 3,
        dotHeight: 9.w(),
        dotWidth: 9.w(),
        dotRadius: 12.s(),
        spacing: 5,
        activeDotColor: Theme.of(context).colorScheme.surface,
        dotColor: Theme.of(context).colorScheme.onPrimaryFixed,
      ),
    );
  }
}