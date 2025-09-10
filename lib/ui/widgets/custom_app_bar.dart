import 'package:chat_app/ui/resources/app_colors.dart';
import 'package:chat_app/ui/widgets/app_mode_button.dart';
import 'package:chat_app/ui/widgets/language_button.dart';
import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key, this.leading});

  final Widget? leading;
  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      leading: leading,
      leadingWidth: double.infinity,
      surfaceTintColor: AppColors.transparent,
      backgroundColor: AppColors.transparent,
      actions: const [
        LanguageButton(),
        SizedBox(
          width: 10,
        ),
        AppModeButton(),
      ],
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => const Size(double.infinity, 50);
}
