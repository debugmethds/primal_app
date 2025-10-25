import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';


class ConsentTextWidgetV2 extends StatelessWidget {
  const ConsentTextWidgetV2({super.key,});


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 37),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
              text: 'By continuing, you agree to our ',
              style: AppTheme.textThemeV2.titleMedium?.copyWith(
                fontWeight: FontWeight.w400,
                color: ThemeConstant.COLOR_TEXT_BODY,
                height: 20/14,
                fontSize: 14,
              ),
            ),
            TextSpan(
              text: 'Terms and Conditions',
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                },
              style: AppTheme.textThemeV2.titleMedium?.copyWith(
                fontWeight: FontWeight.w400,
                color: ThemeConstant.COLOR_ENABLED,
                height: 20/14,
                fontSize: 14,
              ),
            ),
            TextSpan(
              text: ' and ',
              style: AppTheme.textThemeV2.titleMedium?.copyWith(
                fontWeight: FontWeight.w400,
                color: ThemeConstant.COLOR_TEXT_BODY,
                height: 20/14,
                fontSize: 14,
              ),
            ),
            TextSpan(
              text: 'Privacy Policy',
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                },
              style: AppTheme.textThemeV2.titleMedium?.copyWith(
                fontWeight: FontWeight.w400,
                height: 20/14,
                color: ThemeConstant.COLOR_ENABLED,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}