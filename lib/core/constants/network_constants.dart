import 'package:chat_app/core/constants/app_durations.dart';
import 'package:chat_app/core/errors/exceptions.dart';

abstract class NetworkConstants{
  static const String apiKey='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';
  static const Map<String,dynamic> serviceAccountJson = {
    "type": "service_account",
    "project_id": "chatapp-c8c29",
    "private_key_id": "841097539252f06ef75862f2f9ad202caab673c9",
    "private_key":
    "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQCdrzFRG8YTlxO7\nXLqzWI7VkPSH/CF5E5e0GwECWKXG2uMU5mkpGwj4L+HlsCiOUTaapIWmyTHhP9G3\nLbRvD8jzqUW5CzN9wTQ05zIIk3XvbM6b3fkt67WCMHF5bV1n+4oCzH6SU3TT+Wkb\nYDfqWthTfZYQ6UylPA0TyfFDaImZOf8OG5c5u6QYOJG41ZWCWj2KUlZSe9+rUANO\nPgsImKMi8QDFhemA5Z6cI3VNL88/Ht1ECcGjmu/mqHNt9iGz6VZATvc2tjPhsy6I\n+zrThPZQhRYx+CQhV3FA+BQ81i4DnjcgcaZxEjtKoQnpdKSzOVzV/Pp54HOIy9Lx\nUfQSsQNFAgMBAAECggEAFXWdOZOVDl92IP6KrhO0RJ5YmRUYHRksgSdXqNEVpo1t\ncA+3ag+y1cv2a0LhEhU9YChZxAwHjMcZrFs8/gxg5cA4q+k5VbjweO6p4X7oAvCE\n4bOA0N4OMqyTFNpsZtVVv/HCm/ldoeeEhWQ/19YLMLmbrauCcc5NXU8TVYApkb+b\nEOYX6S9L/68JIZEaFoXbB2DoaOnKHvqLapNW2ghLVWjoVBzsLVmUUfG4LekxiS7D\n/HbGjnAtwTWliGNI93EAEPAlJqSLEXpfthzFZD5AK/tHdBVJ8tKq+sW+MRiezjTi\nsr1ixaTZismw+Oe5IMfrW26X5AyHiYOWekJf+OgGVQKBgQDULRNf/QvMeCcm+20j\nYUPY3i2gh2D79dBCqt9Wtpwsfw5X0R0cAyeLi5CtaaeFLoOvr9eo8TWvHrreC0Xz\n2zJYmSQCD0mvIyZQjRBaXzio+SxjmiIBh1tBt2jD+huqiYq7VrPUV3aUXDBe+BbK\nyqoJt65/nKCWd5uyChRY3acn6wKBgQC+QNZdUVF2WiWoYEod7RRlnOdvkBYftFTy\nAOP83sTiZhwwFjbLTUyX24A04kI94lQiQ27UuPne1gJ1NW3dkp+kEswQUBrArNP1\nXOPqjqhPsCspnPP02JjLLgje6wSvMjaW+vbd+2xuQPuJ44plnnoF9Iui4tz3NtBR\npR0brDZljwKBgQCRjTKDYLXdWHeTWFtwL+M5PIEUZIp1jhWGBm4bsD3GkIqoV32e\nn9Na+S0QqTAQPu57cSeCb6YiMfSDKjycorwQ5006VH55tKUuEPcs57GYyQZYdX3q\nio5hsI4gEs0z2hLfnQTUIAPqlqtgGtSX3Rt0exsr06ieUALwydVXeQaYbQKBgAMI\nm6JvSoI9m74ckvH5NssL/nC79m5Y/MXDF9+PWcpWYHqvz/3b5K3DNT8ioHXGJxtI\nwfqoXGueM/nUeUUAMoV2O0TDUjniR5rw+T1jOvHSWE3Yj9dGoOEUgdW0H6X/gflU\nVR1jBe6YIKqpMyq9pSp1JMjbHzTd7eJvZJBtZYynAoGAfn4jgu7WYIPXdi5EcepV\ntBa4lZCWZx/y+0VSaZFheUfgokSCt6Fu2AauO0VvbhID2mTCG/9IDrc5SIEsf+Gx\nPzew98I22udsG3MQ8PcapnQ8yYJrpaEFOUAXEp1OAeoqOWsalBbclallAkWboYoD\nDTve4A2mMYFufcigUfBxoPc=\n-----END PRIVATE KEY-----\n",
    "client_email":
    "chat-app-notification-manager@chatapp-c8c29.iam.gserviceaccount.com",
    "client_id": "111286178392441715242",
    "auth_uri": "https://accounts.google.com/o/oauth2/auth",
    "token_uri": "https://oauth2.googleapis.com/token",
    "auth_provider_x509_cert_url":
    "https://www.googleapis.com/oauth2/v1/certs",
    "client_x509_cert_url":
    "https://www.googleapis.com/robot/v1/metadata/x509/chat-app-notification-manager%40chatapp-c8c29.iam.gserviceaccount.com",
    "universe_domain": "googleapis.com"
  };
  static const List<String> googleApisScopes = [
    "https://www.googleapis.com/auth/userinfo.email",
    "https://www.googleapis.com/auth/firebase.database",
    "https://www.googleapis.com/auth/firebase.messaging",
  ];
  static const String fcmSendServer = 'https://fcm.googleapis.com/fcm/send';
  static const String serverKey = 'AIzaSyDHYdGe_bBHlvNpeB7M10Trene8XY_rKxo';
  static const String baseUrl='https://api.openai.com';
  static const String jsonContentType='application/json';
  static const String contentType='Content-Type';
  static const String chatGptModel='gpt-3.5-turbo';
  static const double temperature=0;
  static const double maxToken=250;
  static const double topP=1;
  static const String accept = "Accept";
  static const String flutterFireCloudMessaging = 'FlutterFire Cloud Messaging';
  static const int successStatusCode = 200;
  static const int failStatusCode = 404;
  static const int chatsHistoryPageSize = 10;
  static const int chatUsersPageSize = 10;
  static const String chatsCollection = 'Chats';
  static const String usersCollection = 'Users';
  static const String unreadMessagesCollection = 'UnreadMessages';
  static const String bearerAuthPrefix = 'Bearer';
  static const String keyEqualPrefix = 'key=';
  static const String imagesFolder = 'Images';
  static const Duration timeoutDuration = AppDurations.d15Sec;
//////////////////////////////////////////////////////////////////////
  static callTimeOutCallback() => throw TimeOutException();
}