import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class RoutingController extends GetxController with StateMixin {

  RxBool isCollapsed = false.obs;
  RxBool isLoading = false.obs;
  RxString currentRoute = "/".obs;
  RxDouble unReadCount = 0.0.obs;
  RxBool userPremiumStatus = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  changeRoute(String newRoute) async{
    currentRoute.value = newRoute;
  }
}
