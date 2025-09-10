part of 'user_bloc.dart';

@immutable
abstract class UserState extends Equatable{
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}
/// Get All Users States
class LoadingAllUsersState extends UserState{}

class FailGetAllUsersState extends UserState{

  final String failMessage;

  FailGetAllUsersState({required this.failMessage});

  @override
  List<Object?> get props => [
    failMessage,
  ];
}

class SuccessGetAllUsersState extends UserState{}

/// Get Current User States
class LoadingCurrentUserState extends UserState{}

class FailGetCurrentUserState extends UserState{

  final String failMessage;

  FailGetCurrentUserState({required this.failMessage});

  @override
  List<Object?> get props => [
    failMessage,
  ];
}

class SuccessGetCurrentUserState extends UserState{}

/// Pick and Upload Product Image States
class LoadingUserProfileImageState extends UserState {}

class FailUploadUserProfileImageState extends UserState {
  final String failMessage;

  FailUploadUserProfileImageState({required this.failMessage});

  @override
  List<Object?> get props => [
    failMessage,
  ];
}

class PickUserProfileImageCanceledState extends UserState {
  final String failMessage;

  PickUserProfileImageCanceledState({required this.failMessage});

  @override
  List<Object?> get props => [
    failMessage,
  ];
}

class SuccessUploadUserProfileImageState extends UserState {}

class WaitingSaveCurrentUserLocallyState extends UserState {}
class CurrentUserSavedLocallyState extends UserState {}

class WaitingRemoveCurrentUserLocallyState extends UserState {}
class CurrentUserRemovedLocallyState extends UserState {}
