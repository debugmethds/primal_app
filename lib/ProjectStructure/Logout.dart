import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../Authentication/Controller/AuthController.dart';
import '../Routing/AppRoutes.dart';
import 'CustomNavigator.dart';
import 'Loader.dart';
import 'Spacers.dart';

class Logout extends StatefulWidget {
  const Logout({Key? key}) : super(key: key);

  @override
  State<Logout> createState() => _LogoutState();
}

class _LogoutState extends State<Logout> {

  AuthController authController = Get.put(AuthController());


  logout(){
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      await authController.callLogout();
      Future.delayed(const Duration(milliseconds: 1500), () {
        CustomNavigator.pushReplace(Routes.LOGIN);
      });

    });
  }

  @override
  void initState() {
    super.initState();
    logout();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Logging Out",
              style: theme.textTheme.titleMedium!.copyWith(
                fontSize: 32,
                fontWeight: FontWeight.w500
              ),
            ),
            CustomSpacers.height4,
            Text("Please wait...",
              style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w400
              ),
            ),
            CustomSpacers.height14,
            const Center(
              child: Loader())

          ],
        ),
      ),
    );
  }
}
