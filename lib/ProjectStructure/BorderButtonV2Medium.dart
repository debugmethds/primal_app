import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'Spacers.dart';

class BorderButtonV2Medium extends StatefulWidget {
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

  const BorderButtonV2Medium(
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
  State<BorderButtonV2Medium> createState() => _BorderButtonV2MediumState();
}

class _BorderButtonV2MediumState extends State<BorderButtonV2Medium> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Container(
      height: widget.height ?? 45,
      constraints: BoxConstraints(
        minWidth: widget.width ?? Get.width,
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: ThemeConstant.COLOR_ENABLED,
          foregroundColor: Colors.white,
          // padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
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
                return ThemeConstant.COLOR_DISABLED;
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
              return Colors.white;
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
                    fontSize: widget.textFontSize ?? 14,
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
