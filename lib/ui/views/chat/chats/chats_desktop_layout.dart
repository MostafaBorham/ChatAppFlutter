import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/app_logo.dart';
import 'package:chat_app/ui/widgets/auth_input_field.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:chat_app/ui/widgets/sign_user_btn.dart';
import 'package:chat_app/ui/widgets/signup_suggestion_line.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ChatsDesktopLayout extends StatefulWidget {
  const ChatsDesktopLayout({super.key});

  @override
  ChatsDesktopLayoutState createState() => ChatsDesktopLayoutState();
}

class ChatsDesktopLayoutState extends State<ChatsDesktopLayout> {
  bool securePassword = false;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w()),
        child: Text('ChatsDesktopLayoutState'),
      ),
    );
  }
}