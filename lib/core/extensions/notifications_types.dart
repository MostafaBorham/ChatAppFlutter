import 'package:chat_app/core/enums/notifications_types.dart';

extension NotificationsTypesExt on NotificationsTypes{
  static NotificationsTypes fromString(String status){
    if(status.toLowerCase() ==NotificationsTypes.newChatMessage.name.toLowerCase()){
      return NotificationsTypes.newChatMessage;
    }
    else{
      return NotificationsTypes.none;
    }
  }
}