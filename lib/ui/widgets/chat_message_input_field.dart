import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:chat_app/ui/widgets/chat_send_icon.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatMessageInputField extends StatelessWidget {
  const ChatMessageInputField({
    super.key,
    required this.chatInputFieldController,
    this.onTap, this.enabled, this.onChanged,
  });

  final TextEditingController chatInputFieldController;
  final GestureTapCallback? onTap;
  final bool? enabled;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      clipBehavior: Clip.hardEdge,
      controller: chatInputFieldController,
      onChanged: onChanged,
      enabled: enabled,
      maxLines: 1,
      style: AppStyles.getSemiBoldStyle(
        fontSize: 16.s(),
        color: Theme.of(context).colorScheme.onPrimaryFixed,
      ),
      cursorColor: Theme.of(context).colorScheme.onPrimaryFixed,
      cursorHeight: 28.w(),
      cursorWidth: 1.w(),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.all(8),
        suffixIcon: GestureDetector(
          onTap: onTap,
          child: const ChatSendIcon(),
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.onSecondary,
        enabledBorder:
            _buildOutlineInputBorder(Theme.of(context).colorScheme.shadow),
        focusedBorder:
            _buildOutlineInputBorder(Theme.of(context).colorScheme.shadow),
      ),
    );
  }

  OutlineInputBorder _buildOutlineInputBorder(Color borderColor) {
    return OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.s()),
        borderSide: BorderSide(
          color: borderColor,
          width: 1,
        ));
  }
}
