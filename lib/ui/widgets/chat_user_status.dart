import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ChatUserStatus extends StatelessWidget {
  const ChatUserStatus({
    super.key,
    required this.label,
    required this.icon,
    this.color,
  });
  final String label;
  final Widget icon;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        icon,
        const SizedBox(
          width: 5,
        ),
        AutoSizeText(
          label.tr(),
          textAlign: TextAlign.center,
          style: AppStyles.getSemiBoldStyle(
              color: color ?? Theme.of(context).colorScheme.onPrimaryFixed,
              fontSize: 10.s()),
        ),
      ],
    );
  }
}
