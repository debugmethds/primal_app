import 'package:flutter/material.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'Spacers.dart';

class UnderlineButtonV2 extends StatefulWidget {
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

  const UnderlineButtonV2(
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
  State<UnderlineButtonV2> createState() => _UnderlineButtonV2State();
}

class _UnderlineButtonV2State extends State<UnderlineButtonV2> {

  bool _isPressed = false;

  Color _getCurrentColor() {
    if (widget.onTap == null) return ThemeConstant.COLOR_DISABLED;
    if (_isPressed) return ThemeConstant.COLOR_PRESSED;
    return ThemeConstant.COLOR_ENABLED;
  }



  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: Container(
        padding: EdgeInsets.only(left: 2, right: 4, bottom: 0, ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: widget.onTap == null ? ThemeConstant.COLOR_TEXT_PLACEHOLDER : _getCurrentColor(),
              width: 1,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            widget.prefixIcon ?? SizedBox.shrink(),

            widget.prefixIcon != null ? CustomSpacers.width4 : SizedBox.shrink(),

            Text(
              widget.buttonText,
              style: AppTheme.textThemeV2.titleMedium!.copyWith(
                fontSize: widget.textFontSize ?? 16,
                fontWeight: widget.textFontWeight ?? FontWeight.w600,
                color: widget.onTap == null ? ThemeConstant.COLOR_TEXT_PLACEHOLDER : _getCurrentColor(),
              ),
            ),

            widget.suffixIcon!=null ? CustomSpacers.width8 : SizedBox.shrink(),

            widget.suffixIcon ?? SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
