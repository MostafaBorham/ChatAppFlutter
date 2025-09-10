import 'package:chat_app/core/constants/app_durations.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:flutter/material.dart';

extension ScrollControllerExt on ScrollController{

  void jumpToListTop() {
    if(hasClients && position.pixels !=
        position.minScrollExtent){
      jumpTo(
        position.minScrollExtent,
      );
    }
  }

  void animateToListTop() {
    if(hasClients && position.pixels !=
        position.minScrollExtent){
      animateTo(
        duration: AppDurations.d500Milli,
        position.minScrollExtent,
        curve: Curves.linear,
      );
    }
  }
}