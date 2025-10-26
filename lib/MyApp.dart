import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'Authentication/Controller/AuthController.dart';
import 'ProjectStructure/AppTheme.dart';
import 'Routing/AppPages.dart';
import 'Utils/Constants.dart';
import 'Utils/ThemeConstant.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // AppTheme appTheme = AppTheme();
    return GetMaterialApp(
      navigatorKey: Get.key,
      popGesture: Get.isPopGestureEnable,
      opaqueRoute: Get.isOpaqueRouteDefault,
      title: 'Piramal',
      debugShowCheckedModeBanner: false,
      initialBinding: BindingsBuilder(() {
        Get.put<AuthController>(AuthController());
      }),
      theme: ThemeData(
          primaryColorDark: ThemeConstant.COLOR_ENABLED,
          primaryColorLight: ThemeConstant.COLOR_TEXT_BODY,
          splashColor: Colors.white,
          colorScheme:  ColorScheme.fromSeed(
            surfaceTint: Colors.transparent,
            onSecondary: ThemeConstant.COLOR_SECONDARY,
            seedColor:  ThemeConstant.COLOR_ENABLED,
            background: Colors.white,
            onPrimary: ThemeConstant.COLOR_SECONDARY,
          ),

          textButtonTheme: TextButtonThemeData(
              style: ButtonStyle(
                overlayColor: MaterialStatePropertyAll(ThemeConstant.COLOR_SECONDARY),
              )
          ),
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: Colors.white,
          primaryColor: ThemeConstant.COLOR_ENABLED,
          indicatorColor: ThemeConstant.COLOR_ENABLED,
          sliderTheme:  SliderThemeData(
            valueIndicatorColor: Colors.white,
            valueIndicatorStrokeColor: ThemeConstant.COLOR_SECONDARY,
            activeTickMarkColor: Colors.red,
            thumbColor: Colors.red,
            activeTrackColor: ThemeConstant.COLOR_SECONDARY,
            inactiveTrackColor: Colors.black12,
          ),
          scrollbarTheme: ScrollbarThemeData(
              trackColor: MaterialStatePropertyAll(ThemeConstant.COLOR_ENABLED),
              thumbColor: MaterialStatePropertyAll(ThemeConstant.COLOR_ENABLED)
          ),
          switchTheme: SwitchThemeData(
            trackColor: MaterialStatePropertyAll(ThemeConstant.COLOR_ENABLED),
            thumbColor: const MaterialStatePropertyAll(Colors.white),
            trackOutlineColor: MaterialStatePropertyAll(Colors.black.withOpacity(0.5)),
            trackOutlineWidth: const MaterialStatePropertyAll(0.5),
          ),
          progressIndicatorTheme: ProgressIndicatorThemeData(
            color:ThemeConstant.COLOR_ENABLED,
          ),
          radioTheme: RadioThemeData(
            //fillColor: MaterialStatePropertyAll(Colors.black.withOpacity(0.4)),
            fillColor: MaterialStateProperty.resolveWith<Color>((states) {
              if (states.contains(MaterialState.selected)) {
                return ThemeConstant.COLOR_ENABLED;
              }
              return  ThemeConstant.COLOR_HEADING;
            }),
            overlayColor:const MaterialStatePropertyAll(Colors.transparent),
            // overlayColor: MaterialStatePropertyAll(Colors.black12),
            visualDensity: const VisualDensity(
                horizontal: VisualDensity.minimumDensity,
                vertical: VisualDensity.minimumDensity),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          tooltipTheme: const TooltipThemeData(
            textStyle: TextStyle(
                color: Colors.black
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                  bottomLeft: Radius.circular(10)),
              boxShadow: [
                BoxShadow(color: Colors.grey,
                  blurRadius: 20.0,
                  offset: Offset(12.0, 12.0),
                ), //BoxShadow
              ],
              color: Colors.white,

            ),
          ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: ThemeConstant.COLOR_ENABLED,
            selectionColor: ThemeConstant.COLOR_ENABLED,
          ),
          chipTheme: const ChipThemeData(
            backgroundColor: Color(0xFFF3F3F3),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                side: BorderSide.none
            ),
          ),
          datePickerTheme: DatePickerThemeData(
            surfaceTintColor: Colors.transparent,
            shadowColor: ThemeConstant.COLOR_ENABLED,
            dayOverlayColor: MaterialStatePropertyAll(ThemeConstant.COLOR_ENABLED,),
            backgroundColor: Colors.white,
            headerBackgroundColor: ThemeConstant.COLOR_ENABLED,
            headerForegroundColor: Colors.white,
            todayBorder: BorderSide(
              color:ThemeConstant.COLOR_ENABLED,
            ),
            cancelButtonStyle: const ButtonStyle(
                textStyle: MaterialStatePropertyAll(TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400
                ),)
            ),
            confirmButtonStyle: const ButtonStyle(
                textStyle: MaterialStatePropertyAll(TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400
                ))
            ),


          ),
          timePickerTheme: TimePickerThemeData(
            dialBackgroundColor: ThemeConstant.COLOR_ENABLED,
            backgroundColor: Colors.white,
            dialHandColor: ThemeConstant.COLOR_ENABLED,
            hourMinuteColor: ThemeConstant.COLOR_ENABLED,
            hourMinuteTextColor: Colors.white,
            hourMinuteTextStyle: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w400
            ),
            cancelButtonStyle: const ButtonStyle(
                textStyle: MaterialStatePropertyAll(TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400
                ),)
            ),
            confirmButtonStyle: const ButtonStyle(
                textStyle: MaterialStatePropertyAll(TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400
                ))
            ),
            dayPeriodColor: ThemeConstant.COLOR_ENABLED.withOpacity(0.6),



          ),
          popupMenuTheme: const PopupMenuThemeData(
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          dropdownMenuTheme: const DropdownMenuThemeData(
              menuStyle: MenuStyle(
                backgroundColor:MaterialStatePropertyAll(Colors.white),
              )
          ),
          checkboxTheme: CheckboxThemeData(
            checkColor: const MaterialStatePropertyAll(Colors.white),
            overlayColor:const MaterialStatePropertyAll(Colors.transparent),
            side: BorderSide(
                width: 2,
                color: Colors.black.withOpacity(0.4)
            ),
            visualDensity: const VisualDensity(
                horizontal: VisualDensity.minimumDensity,
                vertical: VisualDensity.minimumDensity),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          tabBarTheme: TabBarThemeData(
              indicatorColor: ThemeConstant.COLOR_ENABLED,
              overlayColor: MaterialStatePropertyAll(ThemeConstant.COLOR_ENABLED,)
          ),
          dividerTheme: const DividerThemeData(
              thickness: 1,
              color: ThemeConstant.COLOR_ENABLED,
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
              style: ButtonStyle(
                  backgroundColor: MaterialStatePropertyAll(ThemeConstant.COLOR_ENABLED),
                  shape: MaterialStatePropertyAll(RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  )),
                  shadowColor: MaterialStateProperty.all<Color>(ThemeConstant.COLOR_ENABLED,),
                  surfaceTintColor: MaterialStateProperty.all<Color>(ThemeConstant.COLOR_ENABLED,),
                  foregroundColor: const MaterialStatePropertyAll(Colors.white),
                  textStyle: const MaterialStatePropertyAll(
                      TextStyle(fontSize: 16.0, color: Colors.white)))),
          appBarTheme: AppBarTheme(
              backgroundColor: ThemeConstant.COLOR_ENABLED,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black, size: 18),
          ),
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            viewPadding: MediaQuery.of(context).viewPadding.copyWith(bottom: 0),
          ),
          child: child!,
        );
      },
      initialRoute: AppPages.INITIAL,
      getPages:AppPages.routes,
    );
  }
}
