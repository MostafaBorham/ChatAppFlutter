import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/core/constants/localization_constants.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/ui/resources/app_images.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ChatDetailsBackLabelBtn extends StatelessWidget {
  const ChatDetailsBackLabelBtn({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          context.locale==LocalizationConstants.arabicLocale? AppImages.imagesForwardArrowIcon : AppImages.imagesBackArrowIcon,
          fit: BoxFit.contain,
          height: 15.s(),
          width: 15.s(),
          colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.onPrimaryFixed,
              BlendMode.srcIn),
        ),
        const SizedBox(
          width: 8,
        ),
        AutoSizeText(
          AppStrings.back,
          textAlign: TextAlign.center,
          style: AppStyles.getBoldStyle(
              color: Theme.of(context).colorScheme.onPrimaryFixed,
              fontSize: 12.s()),
        ),
      ],
    );
  }
}