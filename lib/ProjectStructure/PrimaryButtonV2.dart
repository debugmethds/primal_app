import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'Spacers.dart';

class PrimaryButtonV2 extends StatefulWidget {
  final Function()? onTap;
  final String buttonText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? bgColor;
  final Color? fontColor;
  final double? height;
  final double? width;
  final EdgeInsets? paddingValue;
  final FontWeight? textFontWeight;
  final double? textFontSize;

  const PrimaryButtonV2(
      {required this.onTap,
        required this.buttonText,
        this.fontColor,
        this.bgColor,
        this.width,
        this.suffixIcon,
        this.height,
        this.paddingValue,
        this.textFontWeight,
        this.prefixIcon,
        this.textFontSize,
        Key? key})
      : super(key: key);

  @override
  State<PrimaryButtonV2> createState() => _PrimaryButtonV2State();
}

class _PrimaryButtonV2State extends State<PrimaryButtonV2> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Container(
      height: widget.height ?? 56,
      constraints: BoxConstraints(
        minWidth: widget.width ?? Get.width,
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 4,
          backgroundColor: ThemeConstant.COLOR_ENABLED,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),

          minimumSize: const Size(120, 56),
        ).copyWith(
          backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
              if (states.contains(MaterialState.disabled)) {
                return ThemeConstant.COLOR_DISABLED;
              }
              if (states.contains(MaterialState.pressed)) {
                return ThemeConstant.COLOR_PRESSED;
              }
              if (states.contains(MaterialState.focused)) {
                return ThemeConstant.COLOR_FOCUSED;
              }
              if (states.contains(MaterialState.hovered)) {
                return ThemeConstant.COLOR_HOVERED;
              }
              return ThemeConstant.COLOR_ENABLED;
            },
          ),
          foregroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
              if (states.contains(MaterialState.disabled)) {
                return Colors.grey[600]!;
              }
              return Colors.white;
            },
          ),
          overlayColor: MaterialStateProperty.all(Colors.transparent),
        ),
        onPressed: widget.onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.prefixIcon ?? const SizedBox.shrink(),
            widget.prefixIcon!= null ? CustomSpacers.width6 : SizedBox.shrink(),
            Flexible(
              child: Text(
                widget.buttonText,
                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                    color: widget.fontColor ?? (widget.onTap==null ? ThemeConstant.COLOR_TEXT_PLACEHOLDER: Colors.white),
                    fontSize: widget.textFontSize ?? 16,
                    // height: 24/16,
                    fontWeight: widget.textFontWeight ?? FontWeight.w600
                ),
              ),
            ),
            widget.suffixIcon ?? const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
