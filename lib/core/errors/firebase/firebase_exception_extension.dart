import 'package:chat_app/core/errors/firebase/firebase_errors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';

extension FirebaseExceptionExt on FirebaseException{
  String getCodeMessage(){
    if(code==FirebaseErrors.emailAlreadyInUseCode){
      return CustomFirebaseErrors.emailAlreadyInUseMessage.tr();
    }
    if(code==FirebaseErrors.invalidEmailCode){
      return CustomFirebaseErrors.invalidEmailMessage.tr();
    }
    if(code==FirebaseErrors.userDisabledCode){
      return CustomFirebaseErrors.userDisabledMessage.tr();
    }
    if(code==FirebaseErrors.userNotFoundCode){
      return CustomFirebaseErrors.userNotFoundMessage.tr();
    }
    if(code==FirebaseErrors.weakPasswordCode){
      return CustomFirebaseErrors.weakPasswordMessage.tr();
    }
    if(code==FirebaseErrors.wrongPasswordCode){
      return CustomFirebaseErrors.wrongPasswordMessage.tr();
    }
    if(code==FirebaseErrors.invalidCredentialCode){
      return CustomFirebaseErrors.invalidCredentialMessage.tr();
    }
    return CustomFirebaseErrors.unknownErrorMessage.tr();
  }
}