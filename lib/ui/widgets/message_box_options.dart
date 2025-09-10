import 'package:chat_app/core/enums/message_react_status.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/domains/entities/chat.dart';
import 'package:chat_app/ui/resources/app_images.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/custom_copy_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MessageBoxOptions extends StatelessWidget {
  const MessageBoxOptions({
    super.key,
    required this.chatItem, this.onLikeTap, this.onDisLikeTap,
  });

  final ChatMessage chatItem;
  final GestureTapCallback? onLikeTap;
  final GestureTapCallback? onDisLikeTap;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onLikeTap,
          child: SvgPicture.asset(
            chatItem.reactStatus==MessageReactStatus.like
                ? AppImages.imagesActiveLikeIcon
                : AppImages.imagesLikeIcon,
            width: 17.w(),
            height: 17.w(),
            colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onPrimaryFixed, BlendMode.srcIn),
          ),
        ),
        const SizedBox(
          width: 16,
        ),
        GestureDetector(
          onTap: onDisLikeTap,
          child: SvgPicture.asset(
            chatItem.reactStatus==MessageReactStatus.disLike
                ? AppImages.imagesActiveDislikeIcon
                : AppImages.imagesDislikeIcon,
            width: 17.w(),
            height: 17.w(),
            colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onPrimaryFixed, BlendMode.srcIn),
          ),
        ),
        const SizedBox(
          width: 30,
        ),
        GestureDetector(
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: chatItem.message)).then(
                  (_) async {
                await Fluttertoast.showToast(
                  msg: AppStrings.copiedToClipboard,
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  timeInSecForIosWeb: 1,
                  textColor: Theme.of(context).colorScheme.onPrimaryFixed,
                  fontSize: 16.0.s(),
                  backgroundColor: Theme.of(context).colorScheme.surface,
                );
              },
            );
            // copied successfully
          },
          child: const CustomCopyWidget(),
        )
      ],
    );
  }
}