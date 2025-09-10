import 'package:chat_app/controllers/app_configs/app_configs_bloc.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppModeButton extends StatelessWidget {
  const AppModeButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AppConfigsBloc.appMode == ThemeMode.dark
        ? IconButton(
            onPressed: () {
              AppConfigsBloc.get(context).add(LightModeEvent());
            },
            icon: const Icon(Icons.light_mode),
            color: Theme.of(context).colorScheme.error,
            iconSize: 25.s(),
          )
        : IconButton(
            onPressed: () {
              AppConfigsBloc.get(context).add(DarkModeEvent());
            },
            icon: const Icon(Icons.dark_mode),
            color: Theme.of(context).colorScheme.error,
            iconSize: 25.s(),
          );
  }
}
