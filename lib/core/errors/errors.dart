import 'package:chat_app/core/localization/strings.dart';

abstract class AppErrors{
  static String offlineErrorMessage= AppStrings.offlineError;
  static String notMatchItemInListErrorMessage= AppStrings.notMatchItemInListError;
  static String serverErrorMessage= AppStrings.serverError;
  static String cacheErrorMessage= AppStrings.cacheError;
  static String invalidPageNumberMessage= AppStrings.invalidPageNumberError;
  static String timeoutMessage= AppStrings.timeoutError;
  static String noCurrentUserMessage= AppStrings.noCurrentUser;
  static String noDeviceTokenMessage= AppStrings.noDeviceToken;
  static String noUserMessage= AppStrings.noCurrentUser;
  static String userPermanentMessage= AppStrings.noCurrentUser;
  static String unknownErrorMessage= AppStrings.noCurrentUser;
}