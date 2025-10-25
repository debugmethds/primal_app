import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio_lib;
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/SyncController.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/Networking/Service/AuthService.dart';
import 'package:primal_app/Utils/CustomResponseModel.dart';

import '../../ProjectStructure/CustomNavigator.dart';
import '../../ProjectStructure/ShowMessages.dart';
import '../../Routing/AppRoutes.dart';
import '../../Utils/PreferenceManager.dart';
import '../Networking/AuthenticationApi.dart';

class AuthController extends GetxController with StateMixin {
  final TextEditingController emailController = TextEditingController();

  RxBool isLoading = false.obs;
  RxBool isLogoutLoading = false.obs;
  RxBool isUpdateAvailable = false.obs;
  RxBool isSendingOTP = false.obs;
  RxBool isLoadingCountries = false.obs;
  RxBool showOTPButton = false.obs;
  RxString? gReCaptchaToken = ''.obs;
  RxBool isAccountDeactivate = false.obs;
  RxInt start = 120.obs;
  RxBool allowRetry = false.obs;

  RxString stErrorMsg = ''.obs;
  RxString stOTPErrorMsg = ''.obs;
  var loginResponse = Rx<CustomResponseModel?>(null);
  RxBool isRedFlagged = false.obs;

  final AuthService _authService = AuthService();
  var loggedInUser = Rx<User?>(null);

  /// Call login API
  Future<bool> login(String email, String password) async {
    isLoading.value = true;
    final CustomResponseModel response =
    await _authService.login(email: email, password: password);

    if (response.status == 200 && response.error == false) {
      final userData = response.data;

      // Convert into User model if needed
      final user = User(
        intId: userData["intId"],
        userName: userData["userName"],
        userEmail: userData["userEmail"],
        userUsername: userData["userUserName"],
        userPhone: userData["userPhone"],
        userPassword: "",
        userBlockStatus: "N", roleEnum: userData["roleEnum"] ?? "",
      );

      loggedInUser.value = user;

      print("user.intId>>> ${user.intId}");

      // Save to prefs
      await PreferenceManager().saveUserRole(userRole: user.roleEnum);
      await PreferenceManager().saveEmail(email: user.userEmail);
      await PreferenceManager().saveName(name: user.userName);
      await PreferenceManager().saveUserId(userId: user.intId);
      await PreferenceManager().saveToken(token: userData["accessToken"]);
      await PreferenceManager().saveProfileId(profileId: user.intId.toString());
      await PreferenceManager().saveLogin(isLoggedIn: true);
      // await Get.put(SyncController()).pushLocalData();
      print("Sending post params in auth ${PreferenceManager().getUserId()} ${PreferenceManager().getToken()}");
      await Get.put(SyncController()).syncAll();
      await Get.put(ProjectController()).loadProjects();
      PreferenceManager().saveSelProjectId(selProjectId: Get.put(ProjectController()).selectedProject.value?.intId);
      isLoading.value = false;
      print("is loading here ${isLoading.value}");
      CustomNavigator.pushTo(Routes.HOME);

      return true;
    } else {
      isLoading.value = false;
      ShowMessages().showSnackBarRed("Oops", response.message ?? "Login failed");
      return false;
    }
  }


  checkIfLoggedIn() async {
    bool isLogin = await PreferenceManager().getLogin();
    // isLogin = true;
    print("isLogin>>> $isLogin");
      if (isLogin) {
        CustomNavigator.pushOff(Routes.HOME);
      } else {
        CustomNavigator.pushReplace(Routes.LOGIN);
      }
  }


  logOut() async {
    await callLogout();
  }

  Future<void> callLogout() async {
    // var data = await AuthenticationApi().logout();
    clearLocalStorage();
  }

  void clearLocalStorage() async{
    PreferenceManager().saveLogin(isLoggedIn: false,);
    PreferenceManager().saveToken(token: "");
    PreferenceManager().saveProfileId(profileId: "");
    PreferenceManager().saveName(name: "");
    PreferenceManager().saveUserId(userId: 0);
    PreferenceManager().saveSelProjectId(selProjectId: 0);
    PreferenceManager().saveLastSync(lastSync: "");
    // CustomNavigator.pushReplace(Routes.LOGIN);
  }

}
