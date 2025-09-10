import 'dart:async';
import 'package:chat_app/core/data/network/repo.dart';
import 'package:chat_app/core/services/local/cache_helper.dart';
import 'package:chat_app/domains/mappers/user_mapper.dart';
import 'package:chat_app/domains/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/domains/entities/user.dart' as user;
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../core/utilities/di.dart';
import '../../core/utilities/functions/image_picker.dart';
import '../../domains/entities/remote_firebase_notification.dart';
import '../auth/auth_bloc.dart';
import '../notification/notification_bloc.dart';
part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  ///Variables
  StreamSubscription<RemoteFirebaseNotification?>? _notificationListener;
  StreamSubscription<User?>? _userAuthStatusStreamSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>?>?>?
      _remoteCurrentUserListener;
  List<user.User> allUsers = [];
  user.User? currentUser;

  ///Constructors
  static UserBloc get(BuildContext context) =>
      BlocProvider.of<UserBloc>(context);
  UserBloc() : super(UserInitial()) {
    on<GetAllUsersEvent>(_getAllUsers);
    // on<GetCurrentUserEvent>(_getCurrentUser);
    // on<ClearCurrentUserEvent>(_clearCurrentUser);
    on<SaveCurrentUserInfoLocallyEvent>(_saveCurrentUserInfoLocally);
    on<RemoveCurrentUserInfoLocallyEvent>(_removeCurrentUserInfoLocally);
    on<PickUserProfileImageEvent>(_pickUserProfileImage);
    on<UploadAndSaveUserProfileImageEvent>(_uploadAndSaveUserProfileImage);
    on<ChangeCurrentUserConnectionStatusEvent>(_changeCurrentUserConnectionStatus);
/*    on<ListenToCurrentUserAccountDevicesTokensEvent>(
        _listenToCurrentUserAccountDevicesTokens);*/
  }

  @override
  Future<void> close() async {
    await removeNotificationInfoListener();
    await removeRemoteCurrentUserListener();
    await removeUserAuthStatusListener();
    return super.close();
  }

  ///Variables Main Methods
  void clearCurrentUser() {
    currentUser = null;
  }

  bool get isCurrentUserNull => currentUser == null;

  void setCurrentUser({required user.User newUser}) {
    currentUser ??= newUser;
    currentUser!.updateAll(newUser: newUser);
  }

  void clearAllUsers() {
    allUsers.clear();
  }

  void addToAllUsers({required user.User newUser}) {
    allUsers.add(newUser);
  }

  void setAllUsers({required List<user.User> newUsers}) {
    allUsers = newUsers;
  }
  ///Events CallBacks

  FutureOr<void> _getAllUsers(
      GetAllUsersEvent event, Emitter<UserState> emit) async {
    emit(LoadingAllUsersState());
    final result = await NetworkRepo.getAllUsers();
    await result.fold(
      (failure) {
        emit(FailGetAllUsersState(failMessage: failure.message));
      },
      (users) async {
        setAllUsers(newUsers: users);
        emit(SuccessGetAllUsersState());
      },
    );
  }


  FutureOr<void> _pickUserProfileImage(
      PickUserProfileImageEvent event, Emitter<UserState> emit) async {
    if (state is! LoadingUserProfileImageState) {
      emit(LoadingUserProfileImageState());
      final pickResult = await pickImage(source: event.source);
      await pickResult.fold(
        (failure) {
          emit(PickUserProfileImageCanceledState(failMessage: failure.message));
        },
        (imagePath) async {
          add(UploadAndSaveUserProfileImageEvent(imageUrl: imagePath));
          // emit(SuccessPickProductImageState());
        },
      );
    }
  }


  FutureOr<void> _uploadAndSaveUserProfileImage(
      UploadAndSaveUserProfileImageEvent event, Emitter<UserState> emit) async {
    final uploadResult = await NetworkRepo.uploadAndSaveUserProfileImage(
        imagePath: event.imageUrl,
        imageStoragePath: DependencyInjector.singletonInstance<Uuid>().v4());

    await uploadResult.fold(
      (failure) {
        emit(FailUploadUserProfileImageState(
          failMessage: failure.message,
        ));
      },
      (newImageUrl) async {
        currentUser!.update(newImage: newImageUrl);
        emit(SuccessUploadUserProfileImageState());
      },
    );
  }

  FutureOr<void> _changeCurrentUserConnectionStatus(
      ChangeCurrentUserConnectionStatusEvent event, Emitter<UserState> emit) async {
    if (!isCurrentUserNull && currentUser!.isOnline!=event.isOnline) {
      NetworkRepo.saveUserConnectionStatus(
              userInfo: currentUser!.copyWith(newIsOnline: event.isOnline));
    }
  }

  FutureOr<void> _saveCurrentUserInfoLocally(
      SaveCurrentUserInfoLocallyEvent event, Emitter<UserState> emit) async {
    emit(WaitingSaveCurrentUserLocallyState());
    setCurrentUser(newUser: event.currentUser);
    await CacheHelper.saveCurrentUserInfo(user: event.currentUser);
    emit(CurrentUserSavedLocallyState());
  }

  Future<FutureOr<void>> _removeCurrentUserInfoLocally(
      RemoveCurrentUserInfoLocallyEvent event, Emitter<UserState> emit) async {
    emit(WaitingRemoveCurrentUserLocallyState());
    clearCurrentUser();
    await CacheHelper.removeCurrentUserInfo();
    emit(CurrentUserRemovedLocallyState());
  }

  ///Streams & Listeners Methods

  void addUserAuthStatusListener() {
    _userAuthStatusStreamSubscription = AuthBloc.getUserAuthStatusStream().listen(_actionWhenUserAuthStateChanged);
  }

  Future removeUserAuthStatusListener() async{
    print('Chat listen to user auth result= remove');
    await _userAuthStatusStreamSubscription?.cancel();
  }

  void _actionWhenUserAuthStateChanged(User? user) {
    if (user!=null) {
      addRemoteCurrentUserListener();
      add(GetAllUsersEvent());
    } else {
      add(RemoveCurrentUserInfoLocallyEvent());
      removeRemoteCurrentUserListener();
      clearAllUsers();
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>>
      getCurrentUserRemotelyStream() {
    return NetworkRepo.getCurrentUserInfoStream();
  }

  void addRemoteCurrentUserListener() {
    _remoteCurrentUserListener = getCurrentUserRemotelyStream()
        .listen(_actionWhenGetRemoteCurrentUserFromStream);
  }

  Future removeRemoteCurrentUserListener() async {
    await _remoteCurrentUserListener?.cancel();
  }

  Future<void> _actionWhenGetRemoteCurrentUserFromStream(
      DocumentSnapshot<Map<String, dynamic>> remoteUserSnapshot) async {
    if (remoteUserSnapshot.data() != null) {
      final userInfo = UserModel.fromJson(remoteUserSnapshot.data()!);
      add(SaveCurrentUserInfoLocallyEvent(currentUser: userInfo.toEntity()));
      final currentDeviceToken = await NetworkRepo.getCurrentDeviceToken();
      if (!(userInfo.devicesTokens?.contains(currentDeviceToken) ?? true)) {
        DependencyInjector.singletonInstance<AuthBloc>()
            .add(SignOutEvent(isForced: true));
      }
    }
  }

  void addNotificationInfoListener() {
    _notificationListener = NotificationBloc
        .remoteNotificationStreamController.stream
        .listen(_notificationListenerAction);
  }

  Future removeNotificationInfoListener() async {
    await _notificationListener?.cancel();
  }

  void _notificationListenerAction(
      RemoteFirebaseNotification? remoteNotification) {}

  ///Static Methods
}
