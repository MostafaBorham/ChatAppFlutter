import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:flutter/material.dart';

class MessageWidget extends StatelessWidget {
  const MessageWidget({
    super.key,
    required this.message,
    required this.color,
    required this.borderRadius,
  });

  final String message;
  final Color color;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(10),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,

      ),
      child: AutoSizeText(message,style: AppStyles.getSemiBoldStyle(
        fontSize: 16.s(),
        color: Theme.of(context).colorScheme.onPrimaryFixed,
      ),),
    );
  }
}