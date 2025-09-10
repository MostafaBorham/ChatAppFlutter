import 'package:chat_app/controllers/app_configs/app_configs_bloc.dart';
import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/routing/app_navigation_observer.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/ui/components/snackbars.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/views/chat/chats/chats_desktop_layout.dart';
import 'package:chat_app/ui/views/chat/chats/chats_mobile_layout.dart';
import 'package:chat_app/ui/views/chat/chats/chats_tablet_layout.dart';
import 'package:chat_app/ui/widgets/adaptive_layout_builder.dart';
import 'package:chat_app/ui/widgets/custom_app_bar.dart';
import 'package:chat_app/ui/widgets/no_internet_view.dart';
import 'package:chat_app/ui/widgets/signout_btn.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../components/toasts.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  ChatsScreenState createState() => ChatsScreenState();
}

class ChatsScreenState extends State<ChatsScreen> {
  late final Widget _myScreenBody;
  final Widget _myMobileLayout = ChatsMobileLayout();
  final Widget _myTabletLayout = const ChatsTabletLayout();
  final Widget _myDesktopLayout = const ChatsDesktopLayout();
  final ChatBloc _mainChatBloc = DependencyInjector.singletonInstance<ChatBloc>();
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
    print('bye chats');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChatBloc>.value(
      value: _mainChatBloc,
  child: PopScope(
      canPop: false,
      child: BlocBuilder<AppConfigsBloc, AppConfigsState>(
        builder: (context, state) {
          return AbsorbPointer(
            absorbing: DependencyInjector.singletonInstance<AuthBloc>().state
                is WaitingSignOutState,
            child: BlocListener<ChatBloc, ChatState>(
              listener: (context, state) {
                if (state is FailGetChatIdState) {
                  showErrorToast(context: context, message: state.failMessage);
                }
                if (state is FailInUpdateChatParamsWhenReceiveNewMessageNotificationState) {
                  showErrorToast(context: context, message: state.failMessage);
                }
                if (state is SuccessGetChatIdState) {
                  _navigateToChatDetails(chatId: state.chatId);
                }
                if (state is SuccessInUpdateChatParamsWhenReceiveNewMessageNotificationState) {
                  _navigateToChatDetails(chatId: state.newChatId);
                }
                if (state is TestState) {
                  Navigator.pushNamed(context, AppRoutes.testScreen);
                }
              },
              child: BlocListener<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is WaitingSignOutState) {
                    showLoaderSnackBar(context: context,message: 'SigningOut ...',loaderSize: 10.s());
                  }
                  if (state is FailSignOutState) {
                    showErrorSnackBar(context: context,message: state.failMessage);
                  } else if (state is SuccessSignOutState) {
                    removeCurrentSnackBar(context: context);
                    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.signinScreen, (_) => false,);
                  }
                },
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
                    child: AppConfigsBloc.isConnectionAvail
                        ? RefreshIndicator(
                            color: Theme.of(context).colorScheme.onPrimaryFixed,
                            backgroundColor:
                                Theme.of(context).colorScheme.surface,
                            onRefresh: () async {
                              DependencyInjector.singletonInstance<UserBloc>()
                                  .add(GetAllUsersEvent());
                            },
                            child: _myScreenBody,
                          )
                        : const Center(child: NoInternetView()),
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

  _navigateToChatDetails({required String chatId}){
    final args = {
      AppKeys.chatIdKey: chatId,
      AppKeys.chatPartnerKey : _mainChatBloc.chatPartner
    };
    if (AppNavigationObserver.currentRouteName ==
        AppRoutes.chatDetailsScreen) {
      Navigator.pushReplacementNamed(
          context, AppRoutes.chatDetailsScreen,
          arguments: args);
    }
    else{
      Navigator.pushNamed(context, AppRoutes.chatDetailsScreen,
          arguments: args);
    }
  }
}
