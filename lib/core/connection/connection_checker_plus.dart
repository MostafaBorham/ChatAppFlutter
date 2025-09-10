import 'package:chat_app/core/utilities/di.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectionCheckerPlus {
  static Future<ConnectivityResult> get connectionType async {
    final resultList= await DependencyInjector.singletonInstance<Connectivity>().checkConnectivity();
    return resultList.first;
  }

  static Stream<List<ConnectivityResult>> connectionStream(){
    return DependencyInjector.singletonInstance<Connectivity>().onConnectivityChanged;
  }
}