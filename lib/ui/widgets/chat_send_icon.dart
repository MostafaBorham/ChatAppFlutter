import 'package:chat_app/core/constants/localization_constants.dart';
import 'package:chat_app/ui/resources/app_images.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:math' as math;

class ChatSendIcon extends StatelessWidget {
  const ChatSendIcon({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36.w(),
      height: 36.w(),
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(4.s())
      ),
      child: AnimatedRotation(turns: context.locale==LocalizationConstants.arabicLocale? math.pi*0.24: 0,
      duration: const Duration(milliseconds: 500),
      child: SvgPicture.asset(AppImages.imagesSendQuestionIcon,fit: BoxFit.contain,width: 20.w(),height: 20.w(),)),
    );
  }
}