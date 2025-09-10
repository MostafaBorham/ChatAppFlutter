import 'package:chat_app/controllers/app_configs/app_configs_bloc.dart';
import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/ui/views/auth/signup/signup_desktop_layout.dart';
import 'package:chat_app/ui/views/auth/signup/signup_mobile_layout.dart';
import 'package:chat_app/ui/views/auth/signup/signup_tablet_layout.dart';
import 'package:chat_app/ui/widgets/adaptive_layout_builder.dart';
import 'package:chat_app/ui/widgets/custom_app_bar.dart';
import 'package:chat_app/ui/widgets/no_internet_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  SignUpScreenState createState() => SignUpScreenState();
}

class SignUpScreenState extends State<SignUpScreen> {
  late final Widget _myScreenBody;
  final Widget _myMobileLayout = SignUpMobileLayout();
  final Widget _myTabletLayout = const SignUpTabletLayout();
  final Widget _myDesktopLayout = const SignUpDesktopLayout();
  @override
  void initState() {
    super.initState();
    _myScreenBody = AdaptiveLayout(
      mobileLayout: (context) => _myMobileLayout,
      tabletLayout: (context) => _myTabletLayout,
      desktopLayout: (context) => _myDesktopLayout,
    );
    AuthBloc.get(context).add(GetSignupNameEvent());
    AuthBloc.get(context).add(GetSignupEmailEvent());
    AuthBloc.get(context).add(GetSignupPasswordEvent());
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
