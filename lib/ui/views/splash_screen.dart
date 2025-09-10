import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/enums/notifications_status.dart';
import 'package:chat_app/core/enums/notifications_types.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/app_logo_animation.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isStartingApp = false;
  late final UserBloc _userBloc;
  late final ChatBloc _chatBloc;

  @override
  void initState() {
    super.initState();
    _userBloc = UserBloc.get(context);
    _chatBloc = DependencyInjector.singletonInstance<ChatBloc>();
    _chatBloc.addNotificationInfoListener();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              AppLogoAnimation(
                onAnimationEnd: () async {
                  await _startingApp();
                },
              ),
              SizedBox(
                height: 20.w(),
              ),
              if (_isStartingApp)
                CircularLoader(
                  size: 20.s(),
                  color: Theme.of(context).colorScheme.surface,
                )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startingApp() async {
    setState(() {
      _isStartingApp = true;
    });
    DependencyInjector.singletonInstance<NotificationBloc>().add(NotificationPermissionRequestEvent());
    if (AuthBloc.isUserAuthenticated()) {
      _userBloc.add(ChangeCurrentUserConnectionStatusEvent(isOnline: true));
      ///Select any Chat Screens will start
      if (NotificationBloc.isCurrentRemoteNotificationAvail() &&
          NotificationBloc.currentRemoteNotification?.type ==
              NotificationsTypes.newChatMessage &&
          NotificationBloc.currentRemoteNotification?.status ==
              NotificationsStatus.openAppInTerminated && _chatBloc.chatPartner!=null && _chatBloc.currentChatId!=null) {
        ///Navigate to ChatDetails Screen
        print(
            'Current chat id in splash=${_chatBloc.currentChatId}');
        Navigator.pushNamedAndRemoveUntil(
            context, AppRoutes.chatDetailsScreen, (route) => false,
            arguments: {
              AppKeys.chatIdKey:
                  _chatBloc.currentChatId,
              AppKeys.chatPartnerKey : _chatBloc.chatPartner
            });
      } else {
        ///Navigate to Chats Screen
        print('Test Current chat id=${_chatBloc.currentChatId}');
        Navigator.pushNamedAndRemoveUntil(
            context, AppRoutes.chatsScreen, (route) => false);
      }
    } else {
      _userBloc.add(ChangeCurrentUserConnectionStatusEvent(isOnline: false));

      ///Navigate to Signin Screen
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.signinScreen,
      );
    }
  }
}
