import 'package:chat_app/core/localization/strings.dart';

abstract class FirebaseErrors{
  static const String invalidEmailCode= 'invalid-email';
  static const String userDisabledCode= 'user-disabled';
  static const String userNotFoundCode= 'user-not-found';
  static const String wrongPasswordCode= 'wrong-password';
  static const String emailAlreadyInUseCode= 'email-already-in-use';
  static const String weakPasswordCode= 'weak-password';
  static const String invalidCredentialCode= 'invalid-credential';
}

abstract class CustomFirebaseErrors{
  static String invalidEmailMessage= AppStrings.emailIsInvalidKey;
  static String userDisabledMessage= AppStrings.accountIsDisabledKey;
  static String userNotFoundMessage= AppStrings.emailNotFoundKey;
  static String wrongPasswordMessage= AppStrings.passwordIsWrongKey;
  static String emailAlreadyInUseMessage= AppStrings.emailIsAlreadyUseKey;
  static String weakPasswordMessage= AppStrings.passwordIsWeakKey;
  static String invalidCredentialMessage= AppStrings.accessInfoIsInvalidKey;
  static String unknownErrorMessage= AppStrings.unknownErrorKey;
}