import 'package:chat_app/controllers/app_configs/app_configs_bloc.dart';
import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/ui/views/auth/signin/signin_desktop_layout.dart';
import 'package:chat_app/ui/views/auth/signin/signin_mobile_layout.dart';
import 'package:chat_app/ui/views/auth/signin/signin_tablet_layout.dart';
import 'package:chat_app/ui/widgets/adaptive_layout_builder.dart';
import 'package:chat_app/ui/widgets/custom_app_bar.dart';
import 'package:chat_app/ui/widgets/no_internet_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  SignInScreenState createState() => SignInScreenState();
}

class SignInScreenState extends State<SignInScreen> {
  late final Widget _myScreenBody;
  final Widget _myMobileLayout = SignInMobileLayout();
  final Widget _myTabletLayout = const SignInTabletLayout();
  final Widget _myDesktopLayout = const SignInDesktopLayout();
  @override
  void initState() {
    super.initState();
    _myScreenBody = AdaptiveLayout(
      mobileLayout: (context) => _myMobileLayout,
      tabletLayout: (context) => _myTabletLayout,
      desktopLayout: (context) => _myDesktopLayout,
    );
    AuthBloc.get(context).add(GetSigninEmailEvent());
    AuthBloc.get(context).add(GetSigninPasswordEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppConfigsBloc, AppConfigsState>(
      builder: (context, state) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: const CustomAppBar(),
          body: SafeArea(
            child: AppConfigsBloc.isConnectionAvail
                ? _myScreenBody
                : const Center(child: NoInternetView()),
          ),
        );
      },
    );
  }
}
