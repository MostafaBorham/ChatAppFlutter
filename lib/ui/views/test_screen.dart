import 'dart:async';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:chat_app/controllers/chat/chat_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/controllers/notification/notification_bloc.dart';
import 'package:chat_app/core/services/local/native_channel_service.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/domains/entities/unread_message.dart';
import 'package:chat_app/domains/entities/user.dart';
import 'package:chat_app/ui/resources/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const TestScreen());
}

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final NotificationBloc _notificationBloc = NotificationBloc();
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationBloc>(
      create: (context) => _notificationBloc..x = 1,
      child: BlocListener<NotificationBloc, NotificationState>(
        listener: (context, state) {
          print('inside main listener');
        },
        child: BlocProvider<NotificationBloc>(
          create: (context) => NotificationBloc()..x = 5,
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(
                title: const Text('Firestore Update Example'),
              ),
              body: BlocListener<NotificationBloc, NotificationState>(
                listener: (context, state) {
                  print('inside second listener');
                },
                child: const Center(
                  child: Column(
                    children: [
                      MyBtn(),
                      MyText(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyBtn extends StatelessWidget {
  const MyBtn({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        NotificationBloc.get(context).setX(10);
      },
      child: const Text('Update Document'),
    );
  }
}

class MyText extends StatelessWidget {
  const MyText({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationBloc, NotificationState>(
      listener: (context, state) {
        print('inside third listener');
      },
      child: AutoSizeText('X=${NotificationBloc.get(context).x}'),
    );
  }
}
