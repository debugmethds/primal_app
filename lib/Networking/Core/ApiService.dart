import 'package:dio/dio.dart';
import 'package:primal_app/Utils/ApiEndPoints.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio dio;

  ApiService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndPoints.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptor for logs
    dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );

    // Add interceptor to inject token + userId dynamically
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = prefServices.getToken(); // from PreferenceManager
          final userId = prefServices.getProfileId();

          if (token.isNotEmpty) {
            options.headers['token'] = token;
          }
          if (userId.isNotEmpty) {
            options.headers['userId'] = userId;
          }

          print("Sending userID and token $userId $token");
          return handler.next(options);
        },
      ),
    );
  }

  /// POST with application/x-www-form-urlencoded body
  Future<Response<T>> postForm<T>(
      String path,
      Map<String, dynamic> formData, {
        Map<String, dynamic>? extraHeaders,
      }) {
    final options = Options(
      contentType: Headers.formUrlEncodedContentType,
      headers: extraHeaders,
    );
    return dio.post<T>(path, data: formData, options: options);
  }

  // generic post/json
  Future<Response<T>> post<T>(
      String path,
      dynamic data, {
        Options? options,
      }) {
    return dio.post<T>(path, data: data, options: options);
  }

  Future<Response<T>> get<T>(
      String path, {
        Map<String, dynamic>? params,
      }) {
    return dio.get<T>(path, queryParameters: params);
  }
}
