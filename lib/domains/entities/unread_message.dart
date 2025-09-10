import 'package:equatable/equatable.dart';

class UnreadMessage extends Equatable {
  String? uid;
  int? count;

  UnreadMessage(
      {this.uid,
        this.count
      });


  UnreadMessage copyWith(
      {String? newUId,
        int? newCount,
      }) =>
      UnreadMessage(
        uid: newUId ?? uid,
        count : newCount ?? count,
      );

  void modifyWith(
      {String? newUId,
        int? newCount,
      }) {
    uid=newUId?? uid;
    count=newCount?? count;
  }

  @override
  List<Object?> get props => [
    uid,
    count,
  ];
}
