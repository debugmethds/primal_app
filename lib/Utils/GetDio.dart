import 'package:dio/dio.dart' as dioLib;
import 'package:primal_app/Utils/PreferenceManager.dart';

import '../ProjectStructure/CurlInterceptor.dart';


class GetDio {
  dioLib.Dio getDio() {
    String token = PreferenceManager().getToken();
    String profileId = PreferenceManager().getProfileId();

    dioLib.Dio dio = dioLib.Dio();

    dio.options.headers["X-ACCESS-TOKEN"] = token;
    dio.options.headers["profileId"] = profileId;
    dio.options.headers["X-PROFILE-ID"] = profileId;
    dio.options.headers["content-type"] = "application/json";
    dio.options.headers["accept"] = "application/json";
    dio.interceptors.add(CurlLoggerDioInterceptor());
    return dio;
  }
}
