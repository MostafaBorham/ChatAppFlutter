import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/ui/components/toasts.dart';
import 'package:chat_app/ui/resources/app_colors.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/localization/strings.dart';
import '../resources/app_images.dart';
import '../resources/app_styles.dart';

class UserProfileHeader extends StatelessWidget {
  UserProfileHeader({
    super.key,
  });

  late UserBloc _userBloc;
  @override
  Widget build(BuildContext context) {
    _userBloc= UserBloc.get(context);
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if(state is FailUploadUserProfileImageState){
          showErrorToast(context: context, message: state.failMessage);
        }
      },
      builder: (context, state) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {

                    _userBloc.add(PickUserProfileImageEvent(source: ImageSource.gallery));
              },
              child: CircleAvatar(
                radius: 30.s(),
                backgroundColor: Theme.of(context).colorScheme.surface,
                backgroundImage: NetworkImage(_userBloc.currentUser?.image??AppImages.notImageFoundPlaceholder),
                child: state is LoadingUserProfileImageState? CircularLoader(
                  color: AppColors.white,
                  size: 20.s(),
                ) : null,
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            AutoSizeText.rich(TextSpan(
                text: '${AppStrings.hi}, ',
                style: AppStyles.getSemiBoldStyle(
                  color: Theme.of(context).colorScheme.onPrimaryFixed,
                  fontSize: 20.s(),
                ),
                children: [
                  TextSpan(
                    text: _userBloc.currentUser?.name ??
                        AppStrings.anonymousUser,
                    style: AppStyles.getBoldStyle(
                      color: Theme.of(context).colorScheme.onPrimaryFixed,
                      fontSize: 20.s(),
                    ),
                  )
                ])),
          ],
        );
      },
    );
  }
}
