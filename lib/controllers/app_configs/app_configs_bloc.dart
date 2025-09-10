import 'dart:async';
import 'package:chat_app/core/connection/connection_checker.dart';
import 'package:chat_app/core/connection/connection_checker_plus.dart';
import 'package:chat_app/core/data/network/repo.dart';
import 'package:chat_app/core/services/local/cache_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/localization_constants.dart';

part 'app_configs_event.dart';
part 'app_configs_state.dart';

class AppConfigsBloc extends Bloc<AppConfigsEvent, AppConfigsState> {
  static late ThemeMode appMode;
  static late StreamSubscription<List<ConnectivityResult>>
      connectionStreamListener;
  static bool isConnectionAvail = true;

  //////////////////////////////////////////////////////////////////////////////

  static AppConfigsBloc get(BuildContext context) =>
      BlocProvider.of<AppConfigsBloc>(context);

  AppConfigsBloc() : super(AppConfigsInitial()) {
    on<ChangeAppLocaleEvent>(_changeAppLocale);
    on<LightModeEvent>(_setLightMode);
    on<DarkModeEvent>(_setDarkMode);
    on<ChangeConnectionStatueEvent>(_changeConnectionStatue);
    on<CloseAppEvent>(_closeApp);
  }

  @override
  Future<void> close() async {
    if (kDebugMode) {
      print('Close Configs Bloc');
    }
    await removeInternetListener();
    return super
        .close(); // Ensures the core `Bloc` resources are properly closed
  }
  //////////////////////////////////////////////////////////////////////////////////////////////

  void addInternetListener() {
    connectionStreamListener = ConnectionCheckerPlus.connectionStream().listen(
      (_) async {
        isConnectionAvail = await ConnectionChecker.isConnected;
        add(ChangeConnectionStatueEvent(isConnected: isConnectionAvail));
      },
    );
  }

  Future removeInternetListener() async {
    await connectionStreamListener.cancel();
  }

  Future<FutureOr<void>> _changeAppLocale(
      ChangeAppLocaleEvent event, Emitter<AppConfigsState> emit) async {
    if (event.context.locale == LocalizationConstants.englishLocale) {
      await event.context.setLocale(LocalizationConstants.arabicLocale);
      emit(ArabicLocaleState());
    } else if (event.context.locale == LocalizationConstants.arabicLocale) {
      await event.context.setLocale(LocalizationConstants.englishLocale);
      emit(EnglishLocaleState());
    }
  }

  Future<FutureOr<void>> _setLightMode(
      LightModeEvent event, Emitter<AppConfigsState> emit) async {
    appMode = ThemeMode.light;
    await CacheHelper.saveAppMode(mode: appMode).then((value) {
      emit(LightModeState());
    });
  }

  Future<FutureOr<void>> _setDarkMode(
      DarkModeEvent event, Emitter<AppConfigsState> emit) async {
    appMode = ThemeMode.dark;
    await CacheHelper.saveAppMode(mode: appMode);
    emit(DarkModeState());
  }

  FutureOr<void> _changeConnectionStatue(
      ChangeConnectionStatueEvent event, Emitter<AppConfigsState> emit) {
    emit(ChangingConnectionStatusState());
    if (event.isConnected) {
      emit(OnlineStatueState());
    } else {
      emit(OfflineStatueState());
    }
  }

  FutureOr<void> _closeApp(CloseAppEvent event, Emitter<AppConfigsState> emit) async{
  }
}
