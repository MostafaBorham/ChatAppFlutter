import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:flutter/material.dart';

class SignUserBtn extends StatelessWidget {
  const SignUserBtn({super.key, required this.color, required this.title, required this.onPressed});

  final Color color;
  final String title;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 7,
      child: Material(
        elevation: 5,
        color: color,
        borderRadius: BorderRadius.circular(10.s()),
        child: MaterialButton(
          onPressed: onPressed,
          minWidth: double.infinity,
          child: AutoSizeText(
            title,
            style: AppStyles.getBoldStyle(),
          ),
        ),
      ),
    );
  }
}