import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/extensions/scroll_controller.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/resources/app_styles.dart';
import 'package:chat_app/ui/widgets/chat_details_header.dart';
import 'package:chat_app/ui/widgets/chat_message_input_field.dart';
import 'package:chat_app/ui/widgets/chat_messages_list.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:chat_app/ui/widgets/circular_scroll_bottom_arrow_btn.dart';
import 'package:chat_app/ui/widgets/separate_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:badges/badges.dart' as badges;

class ChatDetailsMobileLayout extends StatefulWidget {
  const ChatDetailsMobileLayout({
    super.key,
  });
  @override
  ChatDetailsMobileLayoutState createState() => ChatDetailsMobileLayoutState();
}

class ChatDetailsMobileLayoutState extends State<ChatDetailsMobileLayout> {
  final _chatInputController = TextEditingController();
  final _scrollController = ScrollController();
  late final ChatBloc _chatBloc;

  @override
  void initState() {
    _chatBloc = ChatBloc.get(context);
    _chatBloc.addListenerToChatListScrollController(
        controller: _scrollController);
    super.initState();
  }

  @override
  void dispose() {
    _chatInputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is NavigateToChatDetailsState) {
          Navigator.pushNamed(context, AppRoutes.chatDetailsScreen,
              arguments: {AppKeys.chatIdKey: state.chatId,AppKeys.chatPartnerKey : ChatBloc.get(context).chatPartner});
        }

        if (state is SuccessSendMessageState) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController.jumpToListTop();
          });
        }
        if (state is UpdateChatState) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _chatBloc.add(CheckChatScrollControllerStatusEvent(
                controller: _scrollController));
          });
        }
      },
      builder: (context, state) {
        return Stack(
          alignment: AlignmentDirectional.bottomCenter,
          children: [
            Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Flexible(
                  flex: 3,
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: ChatDetailsHeader(),
                  ),
                ),
                const Flexible(flex: 1, child: SeparateLine()),
                Flexible(
                    flex: 10, child: _buildChatDetailsUiBasedOnState(state)),
                const SizedBox(
                  height: 50,
                )
              ],
            ),
            if (_chatBloc.chat != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Stack(
                  alignment: AlignmentDirectional.topCenter,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 25)
                          .copyWith(bottom: 0),
                      child: ChatMessageInputField(
                        chatInputFieldController: _chatInputController,
                        enabled: true,
                        onTap: () {
                          if (_chatInputController.text.isNotEmpty) {
                            FocusManager.instance.primaryFocus?.unfocus();
                            _chatBloc.add(SendMessageEvent(
                              message: _chatInputController.text,
                            ));
                          }
                        },
                      ),
                    ),
                    if (!_chatBloc.isChatListAtLast)
                      badges.Badge(
                        badgeContent: AutoSizeText(
                          _chatBloc.unreadMessagesCount.toString(),
                          textAlign: TextAlign.center,
                          style: AppStyles.getSemiBoldStyle(
                              fontSize: 5.s(),
                              color:
                                  Theme.of(context).colorScheme.onPrimaryFixed),
                        ),
                        position: badges.BadgePosition.topStart(),
                        badgeAnimation: const badges.BadgeAnimation.fade(),
                        showBadge:
                            _chatBloc.unreadMessagesCount > 0,
                        child: CircularScrollBottomArrowBtn(scrollController: _scrollController),
                      )
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildChatDetailsUiBasedOnState(ChatState state) {
    return _chatBloc.chat != null
        ? Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(20),
            child: _chatBloc.chat!.messages.isNotEmpty
                ? ChatMessagesList(
                    scrollController: _scrollController,
                  )
                : FittedBox(
                    alignment: Alignment.center,
                    fit: BoxFit.scaleDown,
                    child: _buildEmptyChatMessagesWidget(),
                  ),
          )
        : Center(
            child: _buildChatMessagesLoader(),
          );
  }

  Widget _buildChatMessagesLoader() => CircularLoader(
        size: 35.s(),
        color: Theme.of(context).colorScheme.surface,
      );
  Widget _buildEmptyChatMessagesWidget() => AutoSizeText(
        AppStrings.noChatStartChatNow,
        style: AppStyles.getSemiBoldStyle(
          fontSize: 16.s(),
          color: Theme.of(context).colorScheme.outline,
        ),
      );
}
