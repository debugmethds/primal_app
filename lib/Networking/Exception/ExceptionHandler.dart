import 'package:dio/dio.dart';

import 'package:primal_app/Utils/CustomResponseModel.dart';

class ExceptionHandler {
  ExceptionHandler._();

  static Future<dynamic> handleException(var e, {url}) async {
    print("Exception start................. $e and runtime ${e.runtimeType} url $url");
    if (e is DioException) {
      print("Exception in API: ${e.requestOptions.path}");
      if(e.response?.statusCode == 401){
      }
      if (e.response != null) {
        return CustomResponseModel(
          message: e.response?.data["message"] ?? "NO MESSAGE PROVIDED",
          data: null,
          status: null,
          error: true,
        );
      } else {
        return CustomResponseModel(
          message: "Something went wrong",
          data: null,
          status: null,
          error: true,
        );
      }
    } else {
      print("Parsing error $e");
      // print("Exception in API 29: ${e.requestOptions.path}");
      return CustomResponseModel(
        message: "This should not have happened!",
        data: null,
        status: 1001,
        error: true,
      );
    }
  }
}
