import 'package:get/get.dart';
import 'package:primal_app/Audit/Pages/AuditSelectLocation.dart';
import 'package:primal_app/Audit/Pages/CheckpointListPage.dart';
import 'package:primal_app/Audit/Pages/FillCategoryCheckpoints.dart';
import 'package:primal_app/Authentication/Pages/HomePage.dart';
import 'package:primal_app/Authentication/Pages/LoginPage.dart';
import 'package:primal_app/Authentication/Pages/SplashPage.dart';
import 'package:primal_app/NC/Pages/AddNcDetails.dart';
import 'package:primal_app/NC/Pages/CheckStatus.dart';
import 'package:primal_app/NC/Pages/ConnectServer.dart';
import 'package:primal_app/NC/Pages/CreateNC.dart';
import 'package:primal_app/NC/Pages/NcReviewDetailPage.dart';
import 'package:primal_app/NC/Pages/NcReviewPage.dart';
import 'package:primal_app/NC/Pages/SelectCategory.dart';
import 'package:primal_app/NC/Pages/SelectLocation.dart';
import 'package:primal_app/NC/Pages/SelectProject.dart';
import 'package:primal_app/NC/Pages/TotalNcListPage.dart';
import 'package:primal_app/Routing/AppRoutes.dart';

import '../Audit/Pages/AuditReview.dart';
import '../Audit/Pages/SelectAuditCategory.dart';
import '../NC/Pages/PendingNcListPage.dart';
import '../ProjectStructure/InformationSubmitConfirmation.dart';
import '../ProjectStructure/Logout.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  // static final List<GetMiddleware> middleWares = [
  //   AuthMiddleware(),
  //   RoutingMiddleware(),
  //   ParamsMiddleware()
  // ];

  static final routes = [
    GetPage(
        name: Routes.SPLASH,
        page: () =>  const SplashPage(),
        transition: Transition.native),
    GetPage(
        name: Routes.LOGIN,
        page: () =>  const LoginPage(),
        transition: Transition.fadeIn),
    GetPage(
        name: Routes.HOME,
        page: () =>  const HomePage(),
        transition: Transition.native),

    GetPage(
        name: Routes.SELECT_PROJECT,
        page: () =>  const SelectProject(),
        transition: Transition.native),
    GetPage(
        name: Routes.SELECT_CATEGORY,
        page: () =>  SelectCategory(
          selectedAreaId: Get.parameters["selectedLocation3"]??"",
          selectedFloorId: Get.parameters["selectedLocation2"]??"",
          selectedTowerId: Get.parameters["selectedLocation1"]??"",
          location4: Get.parameters["location4"]??"",
        ),
        transition: Transition.noTransition),
    GetPage(
        name: Routes.SELECT_LOCATION,
        page: () =>  const SelectLocation(),
        transition: Transition.native),

    GetPage(
        name: Routes.NC_REVIEW,
        page: () =>  const NcReviewPage(),
        transition: Transition.native),

    GetPage(
        name: Routes.LOGOUT,
        page: () => const Logout(),
        transition: Transition.native),

    GetPage(
        name: Routes.NC_REVIEW_DETAIL,
        page: () =>  NcReviewDetailPage(
          ncId: Get.parameters["ncId"]??"",
        ),
        transition: Transition.native),

    GetPage(
        name: Routes.CONNECT_SERVER,
        page: () =>  const ConnectServer(),
        transition: Transition.noTransition),

    GetPage(
        name: Routes.SELECT_AUDIT_CATEGORY,
        page: () =>  SelectAuditCategory(
          selectedAreaId: Get.parameters["selectedLocation3"]??"",
          selectedFloorId: Get.parameters["selectedLocation2"]??"",
          selectedTowerId: Get.parameters["selectedLocation1"]??"",
          location4: Get.parameters["location4"]??"",
          comingFrom: Get.parameters["comingFrom"]??"",
        ),
        transition: Transition.native),
    GetPage(
        name: Routes.SELECT_AUDIT_LOCATION,
        page: () =>  const AuditSelectLocation(),
        transition: Transition.native),
    GetPage(
        name: Routes.FILL_CHECKPOINTS,
        page: () =>  FillCheckPoints(
          selCategoryName: Get.parameters["selCategoryName"] ?? "",
          selCategoryId: Get.parameters["selCategoryId"] ?? "",
          selCheckPointId: Get.parameters["selCheckPointId"] ?? "",
          selCheckPointName: Get.parameters["selCheckPointName"] ?? "",
          selTradeId: Get.parameters["selTradeId"] ?? "",
          selActivityId: Get.parameters["selActivityId"] ?? "",
          selectedLocation1: Get.parameters["selectedLocation1"] ?? "",
          selectedLocation2: Get.parameters["selectedLocation2"] ?? "",
          selectedLocation3: Get.parameters["selectedLocation3"] ?? "",
          selectedLocation4: Get.parameters["location4"] ?? "",
          estimatedDays: Get.parameters["estimatedDays"] ?? "",
        ),
        transition: Transition.native),
    GetPage(
        name: Routes.CHECKPOINTS_LIST,
        page: () =>  CheckpointListPage(
          selCategoryName: Get.parameters["selCategoryName"] ?? "",
          selCategoryId: Get.parameters["selCategoryId"] ?? "",
          selTradeId: Get.parameters["selTradeId"] ?? "",
          selActivityId: Get.parameters["selActivityId"] ?? "",
          selectedLocation1: Get.parameters["selectedLocation1"] ?? "",
          selectedLocation2: Get.parameters["selectedLocation2"] ?? "",
          selectedLocation3: Get.parameters["selectedLocation3"] ?? "",
          selectedLocation4: Get.parameters["location4"] ?? "",
        ),
        transition: Transition.native),



    GetPage(
        name: Routes.REVIEW_AUDIT,
        page: () =>   AuditReview(),
        transition: Transition.native),
    GetPage(
        name: Routes.PENDING_NC,
        page: () =>  const PendingNcListPage(),
        transition: Transition.native),

    GetPage(
        name: Routes.TOTAL_NC,
        page: () =>  const TotalNcListPage(),
        transition: Transition.native),

    GetPage(
        name: Routes.ADD_NC_DETAILS,
        page: () =>  AddNcDetails(
          ncId: Get.parameters["ncId"] ?? "",
          indexOfNc: Get.parameters["indexOfNc"] ?? "",
        ),
        transition: Transition.native),

    GetPage(
        name: Routes.INFORMATION_SUBMITTED,
        page: () => InformationSubmitConfirmation(),
        transition: Transition.noTransition),

    GetPage(
        name: Routes.CHECK_STATUS,
        page: () =>  CheckStatus(),
        transition: Transition.noTransition),


  ];
}
