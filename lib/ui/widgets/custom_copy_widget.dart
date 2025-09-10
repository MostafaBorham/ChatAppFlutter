import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/ui/resources/app_images.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomCopyWidget extends StatelessWidget {
  const CustomCopyWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(AppImages.imagesCopyIcon,
          width: 12.w(),
          height: 12.w(),
          colorFilter: ColorFilter.mode(Theme.of(context).colorScheme.onPrimaryFixed, BlendMode.srcIn),
        ),
        const SizedBox(width: 10,),
        AutoSizeText(AppStrings.copy,style: AppStyles.getSemiBoldStyle(
          fontSize: 14.s(),
          color: Theme.of(context).colorScheme.onPrimaryFixed,
        ),),
      ],
    );
  }
}