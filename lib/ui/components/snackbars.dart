import 'package:chat_app/core/constants/app_durations.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:flutter/material.dart';

void showNormalSnackBar({required BuildContext context, String? message}) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message ?? AppStrings.noMessage,
          style: AppStyles.getBoldStyle(
              fontSize: 15.s(),
              color: Theme.of(context).colorScheme.onPrimaryFixed),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
}

void showSuccessSnackBar({required BuildContext context, String? message}) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message ?? AppStrings.noMessage,
          style: AppStyles.getBoldStyle(
              fontSize: 15.s(),
              color: Theme.of(context).colorScheme.onPrimaryFixed),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
    );
}

void showErrorSnackBar({required BuildContext context, String? message}) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message ?? AppStrings.noMessage,
          style: AppStyles.getBoldStyle(
              fontSize: 15.s(),
              color: Theme.of(context).colorScheme.onPrimaryFixed),
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
}

void showLoaderSnackBar({required BuildContext context, String? message,Color? loaderColor,double? loaderSize}) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircularLoader(
              color: loaderColor?? Theme.of(context).colorScheme.surface,
              size: loaderSize?? 5.s(),
            ),
            const SizedBox(width: 5,),
            Text(
              message ?? AppStrings.noMessage,
              style: AppStyles.getBoldStyle(
                  fontSize: 15.s(),
                  color: Theme.of(context).colorScheme.onPrimaryFixed),
            ),
          ],
        ),
        duration: AppDurations.d100KDays,
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
}

void removeCurrentSnackBar({required BuildContext context,}) {
  ScaffoldMessenger.of(context)
    .removeCurrentSnackBar();
}