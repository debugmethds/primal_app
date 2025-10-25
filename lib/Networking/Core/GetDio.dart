import 'package:dio/dio.dart' as dioLib;
import 'package:primal_app/ProjectStructure/CurlInterceptor.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';


class GetDio {
  dioLib.Dio getDio() {
    String token = PreferenceManager().getToken();
    int userId = PreferenceManager().getUserId();

    dioLib.Dio dio = dioLib.Dio();

    dio.options.headers["userId"] = userId;
    dio.options.headers["token"] = token;
    dio.options.headers["content-type"] = "application/json";
    dio.options.headers["accept"] = "application/json";
    dio.interceptors.add(CurlLoggerDioInterceptor());
    return dio;
  }

}
