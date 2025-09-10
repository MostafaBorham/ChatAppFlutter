import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/ui/resources/app_responsive.dart';
import 'package:chat_app/ui/widgets/all_chats_list.dart';
import 'package:chat_app/ui/widgets/circular_loader.dart';
import 'package:chat_app/ui/widgets/reloadable_empty_list_widget.dart';
import 'package:chat_app/ui/widgets/user_profile_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatsMobileLayout extends StatelessWidget {
  ChatsMobileLayout({super.key});
  late UserBloc _userBloc;
  late BuildContext _layoutContext;

  @override
  Widget build(BuildContext context) {
    _userBloc = UserBloc.get(context);
    _layoutContext = context;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 15),
      child: Column(
        children: [
          UserProfileHeader(),
          SizedBox(
            height: 50.w(),
          ),
          BlocConsumer<UserBloc, UserState>(
            buildWhen: _buildChatsUiWhen,
            builder: (context, state) {
              return Expanded(child: _buildChatsUiBasedOnState(state));
            },
            listener: (context, state) {},
          )
        ],
      ),
    );
  }

  bool _buildChatsUiWhen(UserState previous, UserState current) {
    return current is LoadingAllUsersState ||
        current is SuccessGetAllUsersState ||
        current is FailGetAllUsersState;
  }

  Widget _buildChatsUiBasedOnState(UserState state) {
    if (state is LoadingAllUsersState) {
      return Center(
        child: CircularLoader(
          color: Theme.of(_layoutContext).colorScheme.surface,
          size: 35.s(),
        ),
      );
    } else if (_userBloc.allUsers.isEmpty) {
      return const ReloadableEmptyListWidget();
    } else if (_userBloc.allUsers.isNotEmpty) {
      return const AllChatsList();
    } else {
      return const SizedBox.shrink();
    }
  }
}
