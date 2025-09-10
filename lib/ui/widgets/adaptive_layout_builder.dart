import 'package:flutter/material.dart';

class AdaptiveLayout extends StatelessWidget {
   const AdaptiveLayout(
      {super.key,
        required this.mobileLayout,
        required this.tabletLayout,
        required this.desktopLayout});

  final WidgetBuilder mobileLayout, tabletLayout, desktopLayout;
  @override
  Widget build(BuildContext context) {
    print('hash=$hashCode');
    print('mobileHash=${mobileLayout.hashCode}');
    print('tabletHash=${tabletLayout.hashCode}');
    print('desktopHash=${desktopLayout.hashCode}');
    print('Build Adaptive');
    return LayoutBuilder(builder: (context, constrains) {
      if (constrains.maxWidth < 800) {
        return mobileLayout(context);
      } else if (constrains.maxWidth < 1200) {
        return tabletLayout(context);
      } else {
        return desktopLayout(context);
      }
    });
  }
}