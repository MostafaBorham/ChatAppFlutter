import 'package:chat_app/controllers/app_configs/app_configs_bloc.dart';
import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:uuid/uuid.dart';

abstract class DependencyInjector {
  static final singletonInstance = GetIt.asNewInstance();
  static final factoryInstance = GetIt.asNewInstance();

  static void init() {
    initSingletonInstances();
    initFactoryInstances();
  }
  static void initSingletonInstances() {
    ///Blocs
    ///-> AppConfigsBloc
    singletonInstance.registerLazySingleton<AppConfigsBloc>(() => AppConfigsBloc());
    ///-> AuthBloc
    singletonInstance.registerLazySingleton<AuthBloc>(() => AuthBloc());
    ///-> UserBloc
    singletonInstance.registerLazySingleton<UserBloc>(() => UserBloc());
    ///-> ChatBloc
    singletonInstance.registerLazySingleton<ChatBloc>(() => ChatBloc());
    ///-> NotificationBloc
    singletonInstance.registerLazySingleton<NotificationBloc>(() => NotificationBloc());

    ///Network Connection
    singletonInstance.registerLazySingleton<InternetConnectionChecker>(
        () => InternetConnectionChecker());

    singletonInstance.registerLazySingleton<Connectivity>(
            () => Connectivity());

    ///Image Picker
    singletonInstance.registerLazySingleton<ImagePicker>(
            () => ImagePicker());

    ///UUID
    singletonInstance.registerLazySingleton<Uuid>(
            () => const Uuid());

    singletonInstance.registerLazySingleton<ScrollBehavior>(() => const ScrollBehavior().copyWith(overscroll: false),);
  }
  static void initFactoryInstances() {
    ///Blocs
    ///-> AppConfigsBloc
    factoryInstance.registerFactory<AppConfigsBloc>(() => AppConfigsBloc());
    ///-> AuthBloc
    factoryInstance.registerFactory<AuthBloc>(() => AuthBloc());
    ///-> UserBloc
    factoryInstance.registerFactory<UserBloc>(() => UserBloc());
    ///-> ChatBloc
    factoryInstance.registerFactory<ChatBloc>(() => ChatBloc());
    ///-> NotificationBloc
    factoryInstance.registerFactory<NotificationBloc>(() => NotificationBloc());

    ///Network Connection
    factoryInstance.registerFactory<InternetConnectionChecker>(
            () => InternetConnectionChecker());

    factoryInstance.registerFactory<Connectivity>(
            () => Connectivity());

    ///Image Picker
    factoryInstance.registerFactory<ImagePicker>(
            () => ImagePicker());

    ///UUID
    factoryInstance.registerFactory<Uuid>(
            () => const Uuid());

    factoryInstance.registerFactory<ScrollBehavior>(() => const ScrollBehavior().copyWith(overscroll: false),);
  }
}
