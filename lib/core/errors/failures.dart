import 'package:chat_app/core/errors/errors.dart';

class Failure {
  final String message;

  Failure({required this.message});
}

class ServerFailure extends Failure {
  ServerFailure() : super(message: AppErrors.serverErrorMessage);
}

class NoCurrentUserAuthenticatedFailure extends Failure {
  NoCurrentUserAuthenticatedFailure() : super(message: AppErrors.noCurrentUserMessage);
}

class OfflineFailure extends Failure {
  OfflineFailure() : super(message: AppErrors.offlineErrorMessage);
}

class CacheFailure extends Failure {
  CacheFailure() : super(message: AppErrors.offlineErrorMessage);
}

class NotMatchItemInListFailure extends Failure {
  NotMatchItemInListFailure() : super(message: AppErrors.notMatchItemInListErrorMessage);
}