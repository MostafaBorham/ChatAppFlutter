import 'dart:async';
import 'package:chat_app/core/data/network/repo.dart';
import 'package:chat_app/core/services/local/cache_helper.dart';
import 'package:chat_app/ui/resources/app_images.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/domains/entities/user.dart' as user;
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  bool isPasswordInVisible = true;
  bool forcedSignout = false;
  static User? _currentUserAuth =
      NetworkRepo.getCurrentUserFromFirebase();
  static StreamSubscription<User?>? _authStatusListener;

  static AuthBloc get(BuildContext context) =>
      BlocProvider.of<AuthBloc>(context);
  AuthBloc() : super(AuthInitial()) {
    on<SignUpEvent>(_signUp);
    on<SignInEvent>(_signIn);
    on<SignOutEvent>(_signOut);
    // on<AutomaticSignOutEvent>(_automaticSignOut);
    on<SaveSigninEmailEvent>(_saveSigninEmail);
    on<SaveSigninPasswordEvent>(_saveSigninPassword);
    on<SaveSignupPasswordEvent>(_saveSignupPassword);
    on<SaveSignupEmailEvent>(_saveSignupEmail);
    on<SaveSignupNameEvent>(_saveSignupName);
    on<GetSigninEmailEvent>(_getSigninEmail);
    on<GetSigninPasswordEvent>(_getSigninPassword);
    on<GetSignupPasswordEvent>(_getSignupPassword);
    on<GetSignupEmailEvent>(_getSignupEmail);
    on<GetSignupNameEvent>(_getSignupName);
    on<TogglePasswordVisibilityEvent>(_togglePasswordVisibility);
  }

  @override
  Future<void> close() async {
    await removeUserAuthStatusListener();
    return super.close();
  }

  ///Main Variables Methods

  static setCurrentUserAuth({required User newUser}) {
    _currentUserAuth = newUser;
  }

  static clearCurrentUserAuth() {
    _currentUserAuth = null;
  }

  FutureOr<void> _signUp(SignUpEvent event, Emitter<AuthState> emit) async {
    emit(WaitingSignUpState());
    final result = await NetworkRepo.signUpUser(
        userInfo: user.User(
            name: event.userName,
            email: event.userEmail,
            image: AppImages.notImageFoundPlaceholder,
            isOnline: true,
            password: event.userPassword));
    await result.fold(
      (failure) {
        emit(FailSignUpState(failMessage: failure.message));
      },
      (user) async {
        emit(SuccessSignUpState(signedUser: user));
      },
    );
  }

  FutureOr<void> _signIn(SignInEvent event, Emitter<AuthState> emit) async {
    emit(WaitingSignInState());
    final result = await NetworkRepo.signInUser(
        userInfo: user.User(
      email: event.userEmail,
      password: event.userPassword,
      image: AppImages.notImageFoundPlaceholder,
      isOnline: true,
    ));
    await result.fold(
      (failure) {
        emit(FailSignInState(failMessage: failure.message));
      },
      (user) async {
        emit(SuccessSignInState(signedUser: user));
      },
    );
  }

  FutureOr<void> _signOut(SignOutEvent event, Emitter<AuthState> emit) async {
    ///هظبط حتة تسجيل الخروج من كل الاجهزة
    emit(WaitingSignOutState());
    final signoutResult =
        await NetworkRepo.signOutUserInFirebase(isForced: event.isForced);
    await signoutResult.fold(
      (failure) {
        emit(FailSignOutState(failMessage: failure.message));
      },
      (_) async {
        emit(SuccessSignOutState());
      },
    );
  }

  FutureOr<void> _saveSigninEmail(
      SaveSigninEmailEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.saveSigninEmail(email: event.email);
  }

  FutureOr<void> _saveSigninPassword(
      SaveSigninPasswordEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.saveSigninPassword(password: event.password);
  }

  FutureOr<void> _saveSignupPassword(
      SaveSignupPasswordEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.saveSignupPassword(password: event.password);
  }

  FutureOr<void> _saveSignupEmail(
      SaveSignupEmailEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.saveSignupEmail(email: event.email);
  }

  FutureOr<void> _saveSignupName(
      SaveSignupNameEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.saveSignupName(name: event.name);
  }

  FutureOr<void> _getSigninEmail(
      GetSigninEmailEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.getSigninEmail().then(
      (cacheEmail) {
        emit(GetSigninEmailState(email: cacheEmail));
      },
    );
  }

  FutureOr<void> _getSigninPassword(
      GetSigninPasswordEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.getSigninPassword().then(
      (cachePassword) {
        emit(GetSigninPasswordState(password: cachePassword));
      },
    );
  }

  FutureOr<void> _getSignupPassword(
      GetSignupPasswordEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.getSignupPassword().then(
      (cachePassword) {
        emit(GetSignupPasswordState(password: cachePassword));
      },
    );
  }

  FutureOr<void> _getSignupEmail(
      GetSignupEmailEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.getSignupEmail().then(
      (cacheEmail) {
        emit(GetSignupEmailState(email: cacheEmail));
      },
    );
  }

  FutureOr<void> _getSignupName(
      GetSignupNameEvent event, Emitter<AuthState> emit) async {
    await CacheHelper.getSignupName().then(
      (cacheName) {
        emit(GetSignupNameState(name: cacheName));
      },
    );
  }

  FutureOr<void> _togglePasswordVisibility(
      TogglePasswordVisibilityEvent event, Emitter<AuthState> emit) {
    isPasswordInVisible = !isPasswordInVisible;
    emit(PasswordVisibilityState(isVisible: isPasswordInVisible));
  }

  static bool isUserAuthenticated() {
    return _currentUserAuth != null;
  }

  ///Streams Methods

  addUserAuthStatusListener() {
    _authStatusListener =
        getUserAuthStatusStream().listen(_actionWhenUserAuthStatusChanged);
  }

  Future<void> removeUserAuthStatusListener() async {
    await _authStatusListener?.cancel();
  }

  void _actionWhenUserAuthStatusChanged(User? user) {
    print('in main auth listener');
    user != null ? setCurrentUserAuth(newUser: user) : clearCurrentUserAuth();
  }

  static Stream<User?> getUserAuthStatusStream() {
    return NetworkRepo.getAuthStateStream()
        .distinct(
          (previous, next) => previous?.uid == next?.uid,
        )
        .asBroadcastStream();
  }

  ///Events CallBacks
}
