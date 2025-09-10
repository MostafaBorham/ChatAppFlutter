import 'dart:async';
import 'dart:convert';
import 'package:chat_app/controllers/auth/auth_bloc.dart';
import 'package:chat_app/controllers/user/user_bloc.dart';
import 'package:chat_app/core/constants/app_constants.dart';
import 'package:chat_app/core/data/network/repo.dart';
import 'package:chat_app/core/enums/message_react_status.dart';
import 'package:chat_app/core/enums/notifications_status.dart';
import 'package:chat_app/core/enums/notifications_types.dart';
import 'package:chat_app/core/errors/failures.dart';
import 'package:chat_app/core/extensions/list.dart';
import 'package:chat_app/core/extensions/scroll_controller.dart';
import 'package:chat_app/core/utilities/di.dart';
import 'package:chat_app/domains/entities/chat.dart';
import 'package:chat_app/domains/entities/remote_firebase_notification.dart';
import 'package:chat_app/domains/entities/unread_message.dart';
import 'package:chat_app/domains/mappers/chat_mapper.dart';
import 'package:chat_app/domains/mappers/user_mapper.dart';
import 'package:chat_app/domains/models/chat_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/domains/entities/user.dart' as local_user;
import 'package:uuid/uuid.dart';

import '../../core/constants/app_keys.dart';
import '../notification/notification_bloc.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  List<UnreadMessage> allUnreadMessages = [];
  int x=0;
  ScrollController? chatListController;
  StreamSubscription<RemoteFirebaseNotification?>? _notificationListener;
  Chat? chat;
  local_user.User? chatPartner;
  final UserBloc _userBloc = DependencyInjector.singletonInstance<UserBloc>();
  final NotificationBloc _notificationBloc =
      DependencyInjector.singletonInstance<NotificationBloc>();
  String? currentChatId;
  bool isChatListAtLast = true;
  bool isSendingNow = false;
  int unreadMessagesCount = 0;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? chatStream;
  Stream<DocumentSnapshot<Map<String, dynamic>>>?
      currentReceiverUserUnreadMessagesStream;

  StreamSubscription<User?>? _userAuthStatusStreamSubscription;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _allUnreadMessagesStreamSubscription;
  /////////////////////////////////////////////////////////////////
  static ChatBloc get(BuildContext context) =>
      BlocProvider.of<ChatBloc>(context);
  ChatBloc() : super(ChatInitial()) {
    on<GetChatIdEvent>(_getChatId);
    on<SendMessageEvent>(_sendMessage);
    on<ListenToChatEvent>(_listenToChat);
    on<ListenToCurrentReceiverUserUnreadMessagesEvent>(
        _listenToCurrentReceiverUserUnreadMessages);
    on<ChangeMessageReactStatusEvent>(_changeMessageReactStatus);
    on<CheckChatScrollControllerStatusEvent>(_checkChatScrollControllerStatus);
    on<AnimateToChatListBottomEvent>(_animateToChatListBottom);
    on<ClearUnreadMessageCounterEvent>(_clearUnreadMessageCounter);
  }

  @override
  Future<void> close() async {
    removeListenerToChatListScrollController();
    await removeNotificationInfoListener();
    await removeUserAuthStatusListener();
    await removeAllUnreadMessagesListener();
    print('chat close');
    return super
        .close(); // Ensures the core `Bloc` resources are properly closed
  }
  ///////////////////////////////////////////////////////////////////////////

  ///Variables Main Methods

  void clearChatPartner() {
    chatPartner = null;
  }

  void setChatPartner({required local_user.User newChatPartner}) {
    chatPartner = newChatPartner;
  }

  void clearAllUnreadMessages() {
    allUnreadMessages.clear();
  }

  void addToAllUnreadMessages({required UnreadMessage newUnreadMessage}) {
    allUnreadMessages.add(newUnreadMessage);
  }

  void removeFromAllUnreadMessages({required UnreadMessage newUnreadMessage}) {
    allUnreadMessages.remove(newUnreadMessage);
  }

  void setAllUnreadMessages({required List<UnreadMessage> newUnreadMessages}) {
    allUnreadMessages = newUnreadMessages;
  }

  ///this func user for if current chat user send notification and i open this chat now
  bool isSameCurrentChat({required String chatId}) {
    return currentChatId == chatId;
  }

  void updateCurrentChatId({required String chatId}) {
    currentChatId = chatId;
  }

  void addNotificationInfoListener() {
    _notificationListenerAction(NotificationBloc.currentRemoteNotification);
    _notificationListener = NotificationBloc
        .remoteNotificationStreamController.stream
        .listen(_notificationListenerAction);
  }

  Future removeNotificationInfoListener() async {
    print('remove Notification Listener');
    await _notificationListener?.cancel();
  }

  FutureOr<void> _getChatId(
      GetChatIdEvent event, Emitter<ChatState> emit) async {
    if (state is! LoadingChatIdState) {
      // chatUserId = event.chatUserId;
      emit(LoadingChatIdState(chatUserId: event.user.id!));
      final result = await NetworkRepo.getChatId(chatUserId: event.user.id!);
      await result.fold(
        (failure) {
          emit(FailGetChatIdState(failMessage: failure.message!));
        },
        (newChatId) async {
          updateCurrentChatId(chatId: newChatId);
          setChatPartner(newChatPartner: event.user);
          emit(SuccessGetChatIdState(
              chatId: newChatId, stateId: newChatId.hashCode.toString()));
        },
      );
    }
  }

  FutureOr<void> _sendMessage(
      SendMessageEvent event, Emitter<ChatState> emit) async {
    if (!isSendingNow) {
      isSendingNow = true;
      emit(WaitingSendMessageState());

      ///create new message instance
      final newChatMessage = ChatMessage(
        ownerId: _userBloc.currentUser?.id ?? '',
        message: event.message,
      );
      chat?.messages.add(newChatMessage);
      final result = await NetworkRepo.sendMessageToUser(updatedChat: chat!);
      await result.fold(
        (failure) {
          isSendingNow = false;
          chat?.messages.removeLast();
          emit(FailSendMessageState(failMessage: failure.message!));
        },
        (_) async {
          print('Send Success');
          NetworkRepo.increaseUnreadMessageCounter(
              userId: chatPartner?.id ?? '');
          print('current receiver reloaded');
          print(
              'device token=${chatPartner?.devicesTokens?.first ?? ''}');
          _notificationBloc.add(SendNotificationToUserEvent(
              title:
                  '${AppConstants.chatNotificationTitlePrefix} ${_userBloc.currentUser!.name}',
              body: event.message,
              userDeviceToken:
                  chatPartner?.devicesTokens?.first ?? '',
              data: {
                AppKeys.chatIdKey: currentChatId,
                AppKeys.messageIdKey: NotificationsTypes.newChatMessage.name,
                AppKeys.senderUserIdKey: _userBloc.currentUser?.id,
                AppKeys.receiverUserIdKey: chatPartner?.id,
              }));
        },
      );
    }
  }

  getChatStream({required String chatId}) {
    chatStream = NetworkRepo.getChatStream(chatId: chatId);
  }

  getCurrentReceiverUserUnreadMessagesStream({required String userId}) {
    if(userId.isNotEmpty){
    currentReceiverUserUnreadMessagesStream =
        NetworkRepo.getCurrentReceiverUserUnreadMessagesStream(userId: userId);}
  }

  static Future<void> backgroundNotificationAction(
      RemoteMessage? message) async {
    if (message != null) {
    } else {}
    if (kDebugMode) {
      print("Handling a background message: ${message?.notification}");
    }
  }

  FutureOr<void> _listenToChat(
      ListenToChatEvent event, Emitter<ChatState> emit) async {
    ChatState tmpState = state;
    await emit.onEach(
      chatStream!,
      onData: (chatSnapshot) {
        if (isSendingNow) {
          chat?.messages.removeLast();
        }

        ///this for when send message that we add new message temporary until see if message is send or not and now is sent so should delete message
        final newChat = ChatModel.fromJson(chatSnapshot.data()!).toEntity();
        updateCurrentChatId(chatId: newChat.id);
        if (newChat.messages.length >
            (chat?.messages.length ?? newChat.messages.length)) {
          ///معناها ان ف رسالة جديدة
          if (newChat.messages.last.ownerId ==
              FirebaseAuth.instance.currentUser!.uid) {
            ///معناها ان الرسالة دى منى انا
            // unreadMessageNotifications.value = 0;
            isSendingNow = false;
            tmpState = SuccessSendMessageState();
          } else {
            ///معناها ان الرسالة من الطرف الاخر
            tmpState = UpdateChatState(uid: newChat.hashCode.toString());
          }
        } else {
          ///معناها ان مفيش رسالة جديدة ولاحاجة لكن حصل تفاعل من احد المستخدمين ع رسالة معينة react يعنى
          tmpState = UpdateChatState(uid: newChat.hashCode.toString());
        }
        chat = newChat;
        emit(tmpState);
      },
    );
  }

  FutureOr<void> _listenToCurrentReceiverUserUnreadMessages(
      ListenToCurrentReceiverUserUnreadMessagesEvent event,
      Emitter<ChatState> emit) async {
    await emit.onEach(
      currentReceiverUserUnreadMessagesStream!,
      onData: (unreadMessagesSnapshot) {
        unreadMessagesCount =
            unreadMessagesSnapshot.data()?[AppKeys.unreadMessagesCountKey] ?? 0;
        if (isChatListAtLast) {
          add(ClearUnreadMessageCounterEvent(
              receiverUserId: chatPartner?.id ?? ''));
        }
        emit(UnreadMessagesChangedState());
      },
    );
  }

  FutureOr<void> _changeMessageReactStatus(
      ChangeMessageReactStatusEvent event, Emitter<ChatState> emit) async {
    if (state is! WaitingChangeMessageReactStatusState) {
      emit(WaitingChangeMessageReactStatusState());
      MessageReactStatus newLikeStatue = MessageReactStatus.none;
      if (event.messageItem.reactStatus != event.isLiked) {
        newLikeStatue = event.isLiked;
      }
      final newMessages = chat!.messages
          .map(
            (msg) => msg,
          )
          .toList();
      newMessages.updateItem(
          oldItem: event.messageItem,
          newItem: event.messageItem.copyWith(newIsLiked: newLikeStatue));
      final newChat = chat!.copyWith(newMessages: newMessages);
      final result =
          await NetworkRepo.changeChatAnswerLikeStatus(chat: newChat);

      result.fold((failure) {
        emit(FailChangeMessageReactStatusState(failMessage: failure.message));
      }, (_) {});
    }
  }

  FutureOr<void> _checkChatScrollControllerStatus(
      CheckChatScrollControllerStatusEvent event, Emitter<ChatState> emit) {
    if (event.controller.hasClients) {
      if (event.controller.position.pixels ==
          event.controller.position.minScrollExtent) {
        /// لو وصل للاخر كده
        isChatListAtLast = true;
        add(ClearUnreadMessageCounterEvent(
            receiverUserId: chatPartner?.id ?? ''));
      } else {
        ///لو موصلش للاخر
        isChatListAtLast = false;
      }
      emit(FinishCheckChatScrollControllerState(
          uid: isChatListAtLast.toString()));
    }
  }

  void addListenerToChatListScrollController(
      {required ScrollController controller}) {
    chatListController = controller;
    chatListController!.addListener(_chatListScrollControllerListener);
  }

  void removeListenerToChatListScrollController() {
    chatListController?.removeListener(_chatListScrollControllerListener);
  }

  FutureOr<void> _animateToChatListBottom(
      AnimateToChatListBottomEvent event, Emitter<ChatState> emit) {
    event.controller.animateToListTop();
  }

  FutureOr<void> _clearUnreadMessageCounter(
      ClearUnreadMessageCounterEvent event, Emitter<ChatState> emit) async {
    final result = await NetworkRepo.clearReceiverUserUnreadMessageCounter(
        uid: event.receiverUserId);

    result.fold((failure) {}, (_) {});
  }

  void _chatListScrollControllerListener() {
    add(CheckChatScrollControllerStatusEvent(controller: chatListController!));
  }

/*  FutureOr<void> _getCurrentChatIdFromNotificationInfo(
      GetCurrentChatIdFromNotificationInfoEvent event,
      Emitter<ChatState> emit) {
    final chatId = event.notificationInfo.data[AppKeys.chatIdKey] as String;
    updateCurrentChatId(chatId: chatId);
    emit(SuccessGetChatIdState(
        chatId: chatId, stateId: DependencyInjector.instance<Uuid>().v4()));
  }*/

/*  FutureOr<void> _setUpChatDetailsDataByNotificationInfo(
      SetUpChatDetailsDataByNotificationInfoEvent event,
      Emitter<ChatState> emit) {
    if(event.notificationInfo!=null){
      final currentReceiverUserInfoMap =
      jsonDecode(event.notificationInfo!.data[AppKeys.currentUserKey])
      as Map<String, dynamic>;
      _userBloc.add(UpdateCurrentReceiverUserFromNotificationInfoEvent(
          userInfoMap: currentReceiverUserInfoMap));
      add(GetCurrentChatIdFromNotificationInfoEvent(
          notificationInfo: event.notificationInfo!));
    }
  }*/

  void _notificationListenerAction(
      RemoteFirebaseNotification? remoteNotification) {
    if(remoteNotification?.type == NotificationsTypes.newChatMessage){
      if (AuthBloc.isUserAuthenticated()) {
        final notificationReceiverUserId =
            remoteNotification?.info?.data[AppKeys.receiverUserIdKey] ?? '';
        final notificationSenderUserId =
            remoteNotification?.info?.data[AppKeys.senderUserIdKey] ?? '';
        final notificationChatId =
            remoteNotification?.info?.data[AppKeys.chatIdKey] ?? '';
        print('New RId=$notificationReceiverUserId');
        print('New SId=$notificationSenderUserId');
        print('New CId=$notificationChatId');
        print('New CUId=${_userBloc.currentUser?.id}');
        if (_userBloc.currentUser?.id == notificationReceiverUserId) {
          print('status=${remoteNotification?.status.name}');
          print('info=${remoteNotification?.type.name}');
          print('info=${remoteNotification?.info?.data}');

          switch (remoteNotification?.status) {
            case NotificationsStatus.openAppInBackground:
              {
                final updateResult= _updateChatParamsWhenReceiveNewMessageNotification(newChatIdParam: notificationChatId,newChatPartnerParam: notificationSenderUserId);
                updateResult.fold((failure) {
                  emit(FailInUpdateChatParamsWhenReceiveNewMessageNotificationState(failMessage: failure.message));
                }, (success) {
                  emit(SuccessInUpdateChatParamsWhenReceiveNewMessageNotificationState(newChatId: notificationChatId));
                },);
                return;
              }
            case NotificationsStatus.openAppInTerminated:
              {
                _updateChatParamsWhenReceiveNewMessageNotification(newChatIdParam: notificationChatId,newChatPartnerParam: notificationSenderUserId);
                return;
              }
            default:
            // TODO: Handle this case.
          }
        }
      }
    }
  }

  ///Streams & Listeners Methods

  void addUserAuthStatusListener() {
    _userAuthStatusStreamSubscription = AuthBloc.getUserAuthStatusStream().listen(_actionWhenUserAuthStateChanged);
  }

  Future removeUserAuthStatusListener() async{
    print('Chat listen to user auth result= remove');
    await _userAuthStatusStreamSubscription?.cancel();
  }

  Future<void> _actionWhenUserAuthStateChanged(User? user) async {
    if (user!=null) {
      print('Chat listen to user auth result= auth');
      addAllUnreadMessagesListener();
    } else {
      ///remove AllUnreadMessages listener
      await removeAllUnreadMessagesListener().then((_) {
        clearAllUnreadMessages();
        print('Chat listen to user auth result= not auth');
      },);
    }
  }

  void addAllUnreadMessagesListener() {
    print('start listen to all unread messages');
    _allUnreadMessagesStreamSubscription =getAllUnreadMessagesStream().listen(_actionWhenGetNewUnreadMessage);
  }

  Future removeAllUnreadMessagesListener() async{
    print('start listen to all unread messages');
    await _allUnreadMessagesStreamSubscription?.cancel();
  }

  void _actionWhenGetNewUnreadMessage(QuerySnapshot<Map<String, dynamic>> unreadMessagesSnapshot) {
    print('listen to all unread messages');
    final newAllUnreadMessages = unreadMessagesSnapshot.docs
        .map<UnreadMessage>(
          (doc) => UnreadMessage(
          uid: doc.id,
          count: doc.data()[AppKeys.unreadMessagesCountKey]),
    )
        .toList();
    setAllUnreadMessages(newUnreadMessages: newAllUnreadMessages);
    emit(AllUnreadMessagesChangedState(uid: unreadMessagesSnapshot.hashCode.toString()));
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getAllUnreadMessagesStream() =>
      NetworkRepo.getUnreadMessagesStream();

  Either<Failure,void> _updateChatParamsWhenReceiveNewMessageNotification({required String newChatIdParam,required String newChatPartnerParam}) {
    try {
      final currentChatPartner = _userBloc
          .allUsers.singleWhere(
            (user) => user.id == newChatPartnerParam,
      );
      currentChatId = newChatIdParam;
      chatPartner=currentChatPartner;
      return const Right(null);
    }
    catch(_){
      return Left(NotMatchItemInListFailure());
    }
  }
}
