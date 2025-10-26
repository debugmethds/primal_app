import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:primal_app/Authentication/Controller/AuthController.dart';
import 'package:primal_app/Database/Controller/SyncController.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/Routing/AppRoutes.dart';

import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/Loader.dart';
import '../../ProjectStructure/PrimaryButtonV2.dart';
import '../../ProjectStructure/Spacers.dart';
import '../../Utils/ThemeConstant.dart';
import 'PiramalIntro.dart';
import 'package:get/get.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  AuthController authController = Get.put(AuthController());
  SyncController syncController = Get.put(SyncController());

  bool _obscurePassword = true;
  bool _rememberMe = false;
  late PackageInfo packageInfo;
  String version = "";
  TextEditingController userNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        version = packageInfo.version;
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                vSpacer(88),
                Image.asset(
                  'assets/app_logo.png',
                  width: 212,
                  height: 106,
                ),
                vSpacer(24),
                PiramalIntro(),
                vSpacer(24),
                Text(
                  "Login",
                  style: AppTheme.textThemeV2.bodyMedium?.copyWith(
                    color: Colors.black,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    
                  ),
                ),
                vSpacer(16),
                TextFormField(
                  controller: userNameController,
                  onChanged: (v){
                    setState(() {

                    });
                  },
                  decoration: InputDecoration(
                    hintText: "User Name",
                    hintStyle: Get.theme.textTheme.bodyMedium!.copyWith(
                      fontSize: 14,color: Colors.grey.shade700
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 24,horizontal: 24),
                    prefixIcon: const Icon(Icons.person_outline, color: ThemeConstant.COLOR_ENABLED),
                    suffixIcon: userNameController.text.trim().isNotEmpty?
                    IconButton(
                      icon: const Icon(Icons.close, color: ThemeConstant.COLOR_ENABLED),
                      onPressed: () {
                        userNameController.text = "";
                        setState(() {

                        });
                      },
                    ):SizedBox.shrink(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade400),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:  BorderSide(color: Colors.grey.shade400),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: ThemeConstant.COLOR_ENABLED),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                    obscureText: _obscurePassword,
                    controller: passwordController,
                    decoration: InputDecoration(
                        hintText: "Enter your password",
                      hintStyle: Get.theme.textTheme.bodyMedium!.copyWith(
                          fontSize: 14,color: Colors.grey.shade700
                      ),
                        contentPadding: EdgeInsets.symmetric(vertical: 24,horizontal: 24),
                        prefixIcon: const Icon(Icons.lock_outline_rounded, color: Colors.red),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                          ),

                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:  BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: ThemeConstant.COLOR_ENABLED),
                      ),
                       )),
                vSpacer(32),
                Obx(() {
                    return (authController.isLoading.value)?Loader():
                    PrimaryButtonV2(
                        onTap: (){
                          // CustomNavigator.pushReplace(Routes.HOME);
                          if(userNameController.text.trim().isNotEmpty && passwordController.text.trim().isNotEmpty) {
                            authController.login(
                                userNameController.text.trim().toString(),
                                passwordController.text.trim().toString());
                          }else{
                            ShowMessages().showSnackBarGreen("", "Please enter your username and password");
                          }
                          // authController.login("sumit@gmail.com", "123456");
                        }, buttonText: "Login");
                  }
                ),
                vSpacer(24),

                // Obx(()=>
                //   syncController.isDataSyncLoading.value ? Column(
                //     children: [
                //       Text("Sync in progress, please wait..."),
                //
                //       vSpacer(24),
                //     ],
                //   ) : SizedBox.shrink()
                // ),


                Text(
                  "An Innovation For You",
                  style: AppTheme.textThemeV2.titleSmall?.copyWith(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,

                  ),

                ),
                vSpacer(8),
                Text(
                  "App Version: $version",
                  style: AppTheme.textThemeV2.titleMedium?.copyWith(
                    color: Color(0XFFE34C23),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,

                  ),

                ),
                vSpacer(24),
                Container(
                    height: 4,
                    width: 96,
                    color: Colors.black
                ),






              ],
            ),
          ),

        ),
      ),
    );
  }
}
