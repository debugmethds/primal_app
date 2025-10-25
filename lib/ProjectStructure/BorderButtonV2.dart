import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';

import '../Utils/ThemeConstant.dart';


class BorderButtonV2 extends StatefulWidget {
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

  const BorderButtonV2(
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
  State<BorderButtonV2> createState() => _BorderButtonV2State();
}

class _BorderButtonV2State extends State<BorderButtonV2> {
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
          backgroundColor: widget.bgColor ?? ThemeConstant.COLOR_ENABLED,
          foregroundColor: Colors.white,
          padding: widget.paddingValue ?? const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: widget.onTap != null ? ThemeConstant.COLOR_ENABLED : Colors.transparent),
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(120, 56),
        ).copyWith(
          backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
              if (states.contains(MaterialState.disabled)) {
                return widget.bgColor ?? ThemeConstant.COLOR_DISABLED;
              }
              if (states.contains(MaterialState.pressed)) {
                return Color(0xFFD8E6CC);
              }
              if (states.contains(MaterialState.focused)) {
                return Color(0xFFF2F7EE);
              }
              if (states.contains(MaterialState.hovered)) {
                return ThemeConstant.COLOR_HOVERED;
              }
              return widget.bgColor ?? Colors.white;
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
            widget.prefixIcon!= null ? CustomSpacers.width8 : SizedBox.shrink(),
            Flexible(
              child: Text(
                widget.buttonText,
                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                    color: widget.fontColor ?? (widget.onTap==null ? ThemeConstant.COLOR_TEXT_PLACEHOLDER: ThemeConstant.COLOR_TEXT_HEADING),
                    fontSize: widget.textFontSize ?? 16,
                    fontWeight: widget.textFontWeight ?? FontWeight.w600
                ),
              ),
            ),
            widget.suffixIcon!= null ? CustomSpacers.width8 : SizedBox.shrink(),
            widget.suffixIcon ?? const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
