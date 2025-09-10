import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/domains/entities/unread_message.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../controllers/chat/chat_bloc.dart';
import '../../core/constants/app_keys.dart';
import '../../core/routing/app_navigation_observer.dart';
import '../../core/routing/app_routes.dart';
import '../components/toasts.dart';
import 'chats_list_item.dart';
import 'separate_line.dart';

class AllChatsList extends StatefulWidget {
  const AllChatsList({super.key});

  @override
  State<AllChatsList> createState() => _AllChatsListState();
}

class _AllChatsListState extends State<AllChatsList> {
  late UserBloc _userBloc;
  late ChatBloc _chatBloc;

  @override
  void initState() {
    super.initState();
    _userBloc = UserBloc.get(context);
    _chatBloc = ChatBloc.get(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) => ScrollConfiguration(
        behavior: DependencyInjector.singletonInstance<ScrollBehavior>(),
        child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 20),
            itemBuilder: (context, index) {
              return GestureDetector(
                  onTap: () {
                    _chatBloc.add(
                        GetChatIdEvent(user: _userBloc.allUsers[index]));
                  },
                  child: ChatsListItem(
                    user: _userBloc.allUsers[index],
                    unreadMessagesCount: _getUnreadMessageCountToCurrentUser(
                        _chatBloc.allUnreadMessages,
                        _userBloc.allUsers[index].id!),
                  ));
            },
            separatorBuilder: (context, index) => const SizedBox(
              height: 20,
            ),
            itemCount: UserBloc.get(context).allUsers.length),
      ),
    );
  }

  int _getUnreadMessageCountToCurrentUser(
      List<UnreadMessage> unreadMessages, String uid) {
    final unreadMessage = unreadMessages.singleWhere(
      (element) => element.uid == uid,
      orElse: () => UnreadMessage(),
    );
    if (unreadMessage.uid!=null) {
      return unreadMessage.count!;
    }
    return 0;
  }
}
