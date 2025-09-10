
import 'package:chat_app/core/utilities/di.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class ConnectionChecker {
  static Future<bool> get isConnected =>
      DependencyInjector.singletonInstance<InternetConnectionChecker>().hasConnection;

  static Stream<InternetConnectionStatus> connectionStream(){ /// Take more time
    return DependencyInjector.singletonInstance<InternetConnectionChecker>().onStatusChange;
  }
}