import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:flutter/material.dart';

class FlexibleCircleAvatar extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final double? radius;

  const FlexibleCircleAvatar({super.key,
    required this.child,
    this.backgroundColor = Colors.blue,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: backgroundColor,
      radius: radius?? 10.s(), // Adjust the base radius as needed
      child: FittedBox(
        child: child,
      ),
    );
  }
}
