import 'package:flutter/material.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';

class CircularLoader extends StatelessWidget {
  const CircularLoader({super.key, this.size,this.color});
  final double? size;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size ??25.s(),
      height: size ?? 25.s(),
      child: CircularProgressIndicator(
        color: color?? Theme.of(context).colorScheme.outline,
        strokeWidth: 3.s(),
      ),
    );
  }
}
