import 'package:dio/dio.dart';
import 'package:primal_app/Utils/CustomResponseModel.dart';

class ApiExceptionHandler {
  static CustomResponseModel handle(dynamic e) {
    if (e is DioError) {
      final resp = e.response;

      // If server provided structured error response
      if (resp?.data != null && resp!.data is Map) {
        try {
          return CustomResponseModel.fromMap(resp.data as Map);
        } catch (_) {
          // If response format is unexpected, fallback below
        }
      }

      // Network / timeout / unknown errors
      String msg = 'Request failed';
      if (e.type == DioErrorType.connectionTimeout ||
          e.type == DioErrorType.receiveTimeout) {
        msg = 'Connection timeout';
      } else if (e.type == DioErrorType.unknown && e.error != null) {
        msg = e.error.toString();
      } else if (e.message?.isNotEmpty == true) {
        msg = e.message!;
      }

      return CustomResponseModel(
        message: msg,
        data: null,
        status: resp?.statusCode,
        error: true,
      );
    }

    // Any other unexpected error
    return CustomResponseModel(
      message: 'Unexpected error: $e',
      data: null,
      status: null,
      error: true,
    );
  }
}
