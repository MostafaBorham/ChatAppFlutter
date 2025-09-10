import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/domains/entities/user.dart';
import 'package:chat_app/ui/views/auth/signIn/signIn_screen.dart';
import 'package:chat_app/ui/views/auth/signup/signup_screen.dart';
import 'package:chat_app/ui/views/chat/chat_details/chat_details_screen.dart';
import 'package:chat_app/ui/views/chat/chats/chats_screen.dart';
import 'package:chat_app/ui/views/splash_screen.dart';
import 'package:chat_app/ui/views/test_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class AppRouter {
  static Route<dynamic> onGenerate(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splashScreen:
        return CupertinoPageRoute(
            settings: settings, builder: (_) => const SplashScreen());
    ////////////////////////////////////////////////////////////////
      case AppRoutes.testScreen:
        return CupertinoPageRoute(
            settings: settings, builder: (_) =>  const TestScreen());
    ////////////////////////////////////////////////////////////////
      case AppRoutes.signinScreen:
        return CupertinoPageRoute(
            settings: settings, builder: (_) => const SignInScreen());
    ////////////////////////////////////////////////////////////////
      case AppRoutes.signupScreen:
        return CupertinoPageRoute(
            settings: settings, builder: (_) => const SignUpScreen());
    ////////////////////////////////////////////////////////////////
      case AppRoutes.chatsScreen:
        return CupertinoPageRoute(
            settings: settings,
            builder: (_) =>
            const ChatsScreen());
    ////////////////////////////////////////////////////////////////
      case AppRoutes.chatDetailsScreen:
        final Map argsMap = (settings.arguments??{}) as Map;
        final String chatId = argsMap[AppKeys.chatIdKey]??'';
        final User chatPartner = argsMap[AppKeys.chatPartnerKey]??'';
        return CupertinoPageRoute(
            settings: settings,
            builder: (_) =>
                ChatDetailsScreen(
                  chatId: chatId,
                  chatPartner: chatPartner,
                ));
    ////////////////////////////////////////////////////////////////
      default:
        return CupertinoPageRoute(
            settings: settings, builder: (_) => const SizedBox.shrink());
    }
  }
}
