import 'package:dio/dio.dart';
import 'package:primal_app/Networking/Core/ApiService.dart';
import 'package:primal_app/Networking/Exception/ApiExceptionHandler.dart';
import 'package:primal_app/Utils/ApiEndPoints.dart';
import 'package:primal_app/Utils/CustomResponseModel.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<CustomResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final Response response = await _api.postForm(
        ApiEndPoints.loginEndPoint,
        {
          'email': email,
          'password': password,
        },
      );
      if (response.data is Map) {
        return CustomResponseModel.fromMap(response.data as Map);
      }
      return CustomResponseModel(
        message: 'Success',
        data: response.data,
        status: response.statusCode,
        error: false,
      );
    } catch (e) {
      return ApiExceptionHandler.handle(e);
    }
  }
}
