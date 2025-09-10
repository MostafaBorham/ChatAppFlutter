import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:flutter/material.dart';
import '../../core/localization/strings.dart';
import '../resources/app_styles.dart';

class ReloadableEmptyListWidget extends StatelessWidget {
  const ReloadableEmptyListWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: DependencyInjector.singletonInstance<ScrollBehavior>(),
      child: ListView(
        shrinkWrap: true,
        children: [
          SizedBox(
            height: 200.h(),
          ),
          Center(
            child: AutoSizeText(
              AppStrings.noCurrentUser,
              style: AppStyles.getBoldStyle(
                  color: Theme.of(context).colorScheme.onPrimaryFixed,
                  fontSize: 30.s()),
            ),
          ),
        ],
      ),
    );
  }
}