import 'package:chat_app/app_init.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/core/services/local/cache_helper.dart';
import 'package:chat_app/core/services/network/dio_helper.dart';
import 'package:chat_app/core/localization/configs.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/firebase_options.dart';
import 'controllers/app_configs/app_configs_bloc.dart';
import 'controllers/auth/auth_bloc.dart';
import 'controllers/user/user_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DependencyInjector.init();
  DioHelper.init();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await EasyLocalization.ensureInitialized();
  await CacheHelper.init();
  /////////////////////////////////
  DependencyInjector.singletonInstance<AuthBloc>().addUserAuthStatusListener();
  DependencyInjector.singletonInstance<UserBloc>().addUserAuthStatusListener();
  DependencyInjector.singletonInstance<ChatBloc>().addUserAuthStatusListener();
  NotificationBloc.addNotificationStreamListenerWhenOpenAppInBackgroundMode();
  NotificationBloc.addNotificationStreamListenerInForegroundMode();
  NotificationBloc.getNotificationInBackgroundMode(notificationListenerAction: NotificationBloc.backgroundNotificationAction);
  await NotificationBloc.getNotificationWhenOpenAppInTerminateMode();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown
  ]).then((_) => runApp(LocalizationInit(
          child: MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (context) => DependencyInjector.singletonInstance<AppConfigsBloc>()
                ..addInternetListener()),
          BlocProvider(
              create: (context) => DependencyInjector.singletonInstance<UserBloc>()),
          BlocProvider(
              create: (context) =>
                  DependencyInjector.singletonInstance<NotificationBloc>()),
          BlocProvider(
              create: (context) => DependencyInjector.singletonInstance<AuthBloc>()),
        ],
        child: const ChatApp(),
      ))));
}
