
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:primal_app/Utils/GetDio.dart';

import '../../Utils/ApiEndPoints.dart';


class AuthenticationApi {
  var dio = GetDio().getDio();

  //Logout
  Future<dynamic> logout() async {
    // print(
    //     "Logout from api logout.......................${ApiEndPoints.logoutURL}");
    // try {
    //   Response response = await dio.get(
    //     ApiEndPoints.logoutURL,
    //   );
    //   print('qwertyu>>logout> ${response.data} ${ApiEndPoints.logoutURL}');
    //   return CustomResponseModel(
    //       message: response.data["message"],
    //       statusCode: response.data["status"],
    //       statusEnum: response.data["statusCode"],
    //       statusSubEnum: response.data["statusSubCode"],
    //       data: response.data["statusCode"] == ResponseStatus.NO_CONTENT
    //           ? false
    //           : true);
    // } catch (e) {
    //   return ExceptionHandler.handleException(e);
    // }
  }

}
