import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/constants/network_constants.dart';
import 'package:dio/dio.dart';

abstract class DioHelper {
  static Dio? dio;

  static init() {
    dio = Dio(BaseOptions(
      receiveDataWhenStatusError: true,
      baseUrl: NetworkConstants.baseUrl,
      responseType: ResponseType.json,
      contentType: NetworkConstants.jsonContentType,
      connectTimeout: NetworkConstants.timeoutDuration,
      headers: {
        AppKeys.authorizationKey : '${NetworkConstants.bearerAuthPrefix} ${NetworkConstants.apiKey}',
      }
    ));
  }

  static Future<Response> getData(
      {String? endPoint,
        Map<String, dynamic>? body,
        Map<String, dynamic>? params}) async {
    return await dio!.get(
      endPoint!,
      data: body,
      queryParameters: params,
    );
  }

  static Future<Response> postData(
      {String? endPoint,
        Map<String, dynamic>? body,
        Map<String, dynamic>? params}) async {
    return await dio!.post(endPoint!, data: body, queryParameters: params);
  }
}
