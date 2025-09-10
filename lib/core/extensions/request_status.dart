import '../enums/request_status.dart';

extension RequestStatusExt on RequestStatus{
  static RequestStatus fromString(String status){
    if(status.toLowerCase() ==RequestStatus.loading.name.toLowerCase()){
      return RequestStatus.loading;
    }
    else if(status.toLowerCase() ==RequestStatus.success.name.toLowerCase()){
      return RequestStatus.success;
    }
    else if(status.toLowerCase() ==RequestStatus.error.name.toLowerCase()){
      return RequestStatus.error;
    }
    else{
      return RequestStatus.none;
    }
  }
}