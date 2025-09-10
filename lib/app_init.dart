import 'package:chat_app/controllers/app_configs/app_configs_bloc.dart';
import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/core/routing/app_navigation_observer.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/core/routing/router.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'ui/resources/app_responsive.dart';
import 'ui/resources/app_themes.dart';

class ChatApp extends StatefulWidget {
  const ChatApp({super.key});

  @override
  State<ChatApp> createState() => _ChatAppState();
}

class _ChatAppState extends State<ChatApp> with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // Add observer
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this); // Add observer
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.inactive) {
      DependencyInjector.singletonInstance<UserBloc>().add(
          ChangeCurrentUserConnectionStatusEvent(isOnline: false));
    }
    else if (state == AppLifecycleState.resumed) {
      if (AuthBloc.isUserAuthenticated()) {
        DependencyInjector.singletonInstance<UserBloc>().add(
            ChangeCurrentUserConnectionStatusEvent(isOnline: true));
      }
      else {
        DependencyInjector.singletonInstance<UserBloc>().add(
            ChangeCurrentUserConnectionStatusEvent(isOnline: false));
      }
    }
    debugPrint('MyAppState=$state');
  }

  @override
  Widget build(BuildContext context) {
    /// Responsive Init
    AppResponsive.context = context;

    ///
    return BlocBuilder<AppConfigsBloc, AppConfigsState>(
      builder: (context, state) {
        return MaterialApp(
          title: AppStrings.appName,
          navigatorKey: _navigatorKey,
          debugShowCheckedModeBanner: false,
          locale: context.locale,
          theme: AppThemes.getLightModeTheme(),
          darkTheme: AppThemes.getDarkModeTheme(),
          themeMode: AppConfigsBloc.appMode,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          onGenerateRoute: AppRouter.onGenerate,
          initialRoute: AppRoutes.splashScreen,
          navigatorObservers: [
            AppNavigationObserver(),
          ],
        );
      },
    );
  }
}
