import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:flutter/material.dart';

class SeparateLine extends StatelessWidget {
  const SeparateLine({super.key, this.thickness, this.color});
  final double? thickness;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1.w(),
      thickness: thickness?? 1,
      color: color?? Theme.of(context).colorScheme.outline,
    );
  }
}