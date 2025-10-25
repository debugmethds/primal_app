import 'package:flutter/material.dart';
import 'package:primal_app/Authentication/Controller/AuthController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/SyncController.dart';
import 'package:primal_app/Database/Dao/UserDao.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/Routing/AppRoutes.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';

import 'PiramalIntro.dart';
import 'package:get/get.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  AuthController authController = Get.put(AuthController());
  ProjectController projectController = Get.put(ProjectController(), permanent: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      await projectController.loadProjects();
      authController.checkIfLoggedIn();
      // Future.delayed(const Duration(milliseconds: 1500), () {
      //
      // });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: const EdgeInsets.symmetric(horizontal:18),
        child: Column(
          children: [
            vSpacer(188),
            Image.asset(
              'assets/app_logo.png',
              width: 212,
              height: 106,
            ),
            vSpacer(44),
            PiramalIntro(),
            vSpacer(44),
            Text(
              "Building Trust, Ensuring Quality",
              textAlign: TextAlign.center,
              style: AppTheme.textThemeV2.bodyMedium!.copyWith(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,

              ),

            ),
            vSpacer(24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Smart Construction Quality Inspections for a Safer Tomorrow",
                      textAlign: TextAlign.center,
                      style: AppTheme.textThemeV2.bodyMedium?.copyWith(
                          color: const Color(0XFF4B5563),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,

            ),
                    ),
                  ),
                ],
              ),
            ),
            // vSpacer(52),
            // PrimaryButtonV2(
            //     onTap: (){
            //       authController.checkIfLoggedIn();
            //       // CustomNavigator.pushTo(Routes.LOGIN);
            //       // Get.put(SyncController()).syncAll();
            //     }, buttonText: "Get Started")

          ],
        ),
      ),
    );
  }
}


