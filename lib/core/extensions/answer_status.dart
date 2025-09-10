import 'package:chat_app/core/enums/message_react_status.dart';

extension AnswerStatusExt on String{
  MessageReactStatus getReactStatue(){
    if(toLowerCase() ==MessageReactStatus.like.name.toLowerCase()){
      return MessageReactStatus.like;
    }
    else if(toLowerCase() ==MessageReactStatus.disLike.name.toLowerCase()){
      return MessageReactStatus.disLike;
    }
    else{
      return MessageReactStatus.none;
    }
  }
}