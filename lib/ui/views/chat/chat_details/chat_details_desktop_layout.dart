import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/core/localization/strings.dart';
import 'package:chat_app/core/routing/app_routes.dart';
import 'package:chat_app/domains/mappers/chat_mapper.dart';
import 'package:chat_app/domains/models/chat_model.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/app_logo.dart';
import 'package:chat_app/ui/widgets/auth_input_field.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:chat_app/ui/widgets/sign_user_btn.dart';
import 'package:chat_app/ui/widgets/signup_suggestion_line.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ChatDetailsDesktopLayout extends StatefulWidget {
  const ChatDetailsDesktopLayout({super.key});

  @override
  ChatDetailsDesktopLayoutState createState() => ChatDetailsDesktopLayoutState();
}

class ChatDetailsDesktopLayoutState extends State<ChatDetailsDesktopLayout> {
  bool securePassword = false;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    print('Desktop Rebuild');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: ChatBloc.get(context).chatStream,
        builder: (context, snapshot) {
          if(snapshot.hasData)
          {
            ChatBloc.get(context).chat=ChatModel.fromJson(snapshot.data!.data()!).toEntity();
            print(ChatBloc.get(context).chat!.messages[0].message);
          }
          return Column(
            children: [
              Text(ChatBloc.get(context).chat?.messages.first.message??'NULL'),
            ],
          );
        });
  }
}