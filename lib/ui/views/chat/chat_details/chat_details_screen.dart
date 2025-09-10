import 'package:chat_app/controllers/app_configs/app_configs_bloc.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/constants/shared_widgets.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/domains/entities/user.dart';
import 'package:chat_app/ui/views/chat/chat_details/chat_details_desktop_layout.dart';
import 'package:chat_app/ui/views/chat/chat_details/chat_details_mobile_layout.dart';
import 'package:chat_app/ui/views/chat/chat_details/chat_details_tablet_layout.dart';
import 'package:chat_app/ui/widgets/adaptive_layout_builder.dart';
import 'package:chat_app/ui/widgets/custom_app_bar.dart';
import 'package:chat_app/ui/widgets/signout_btn.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../controllers/auth/auth_bloc.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/routing/app_navigation_observer.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../components/toasts.dart';

class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen({
    super.key,
    required this.chatId,
    required this.chatPartner,
  });

  final String chatId;
  final User chatPartner;
  @override
  ChatDetailsScreenState createState() => ChatDetailsScreenState();
}

class ChatDetailsScreenState extends State<ChatDetailsScreen> {
  late final Widget _myScreenBody;
  final Widget _myMobileLayout = const ChatDetailsMobileLayout();
  final Widget _myTabletLayout = const ChatDetailsTabletLayout();
  final Widget _myDesktopLayout = const ChatDetailsDesktopLayout();
  final ChatBloc _mainChatBloc =
      DependencyInjector.singletonInstance<ChatBloc>();

  @override
  void initState() {
    super.initState();
    _myScreenBody = AdaptiveLayout(
      mobileLayout: (context) => _myMobileLayout,
      tabletLayout: (context) => _myTabletLayout,
      desktopLayout: (context) => _myDesktopLayout,
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChatBloc>.value(
      value: _mainChatBloc,
      child: BlocListener<ChatBloc, ChatState>(
        listener: (context, state) {
          if (state is FailGetChatIdState) {
            showErrorToast(context: context, message: state.failMessage);
          }
          if (state
              is FailInUpdateChatParamsWhenReceiveNewMessageNotificationState) {
            showErrorToast(context: context, message: state.failMessage);
          }
          if (state is SuccessGetChatIdState) {
            _navigateToChatDetails(chatId: state.chatId);
          }
          if (state
              is SuccessInUpdateChatParamsWhenReceiveNewMessageNotificationState) {
            _navigateToChatDetails(chatId: state.newChatId);
          }
        },
        child: BlocBuilder<AppConfigsBloc, AppConfigsState>(
          builder: (context, state) {
            return AbsorbPointer(
              absorbing: DependencyInjector.singletonInstance<AuthBloc>().state
                  is WaitingSignOutState,
              child: PopScope(
                canPop: Navigator.canPop(context),
                onPopInvoked: (didPop) {
                  if (!didPop) {
                    Navigator.pushReplacementNamed(
                        context, AppRoutes.chatsScreen);
                  }
                },
                child: BlocProvider<ChatBloc>(
                  create: (context) =>
                      DependencyInjector.factoryInstance<ChatBloc>()
                        ..setChatPartner(newChatPartner: widget.chatPartner)
                        ..getChatStream(chatId: widget.chatId)
                        ..add(ListenToChatEvent())
                        ..getCurrentReceiverUserUnreadMessagesStream(
                            userId: _mainChatBloc.chatPartner?.id ?? '')
                        ..add(ListenToCurrentReceiverUserUnreadMessagesEvent()),
                  child: Scaffold(
                    extendBodyBehindAppBar: true,
                    appBar: CustomAppBar(
                      leading: AppConfigsBloc.isConnectionAvail
                          ? const Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: SignOutBtn())
                          : null,
                    ),
                    body: SafeArea(
                      child: IndexedStack(
                        index: AppConfigsBloc.isConnectionAvail ? 1 : 0,
                        children: [
                          SharedWidgets.centeredNoInternet,
                          _myScreenBody,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  _navigateToChatDetails({required String chatId}) {
    final args = {
      AppKeys.chatIdKey: chatId,
      AppKeys.chatPartnerKey: _mainChatBloc.chatPartner
    };
    if (AppNavigationObserver.currentRouteName == AppRoutes.chatDetailsScreen) {
      Navigator.pushReplacementNamed(context, AppRoutes.chatDetailsScreen,
          arguments: args);
    } else {
      Navigator.pushNamed(context, AppRoutes.chatDetailsScreen,
          arguments: args);
    }
  }
}
