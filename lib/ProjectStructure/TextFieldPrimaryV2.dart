import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'package:get/get.dart';


class TextFieldPrimaryV2 extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final String? label;
  final TextStyle? labelStyle;
  final TextStyle? textStyle;
  final Function? onEnterPress;
  final Function? onChanged;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  // final Widget? suffix;
  final bool? enabled;
  final bool? isMandatory;
  final bool? isDatePicker;
  final bool? isLabelNeeded;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? arrTextInputFormatter;
  final int? maxLines;
  final int? maxLetterLength;
  final int? minLines;
  final TextInputType? keyboardType;
  final List<String>? autofillHints;
  final TextAlign? textAlign;
  final EdgeInsets? contentPadding;
  final TextInputAction? textInputAction;
  final Color? disabledBgColor;
  final bool isMob;
  final  FocusNode? focusNode;

  const TextFieldPrimaryV2(
      {required this.controller,
        this.label,
        required this.hint,
        this.maxLetterLength,
        this.onChanged,
        Key? key,
        this.arrTextInputFormatter,
        this.isMandatory,
        this.onEnterPress,
        this.suffixIcon,
        this.enabled,
        this.isLabelNeeded = true,
        this.onTap,
        this.validator,
        this.labelStyle,
        this.textStyle,
        this.maxLines,
        this.isDatePicker,
        this.keyboardType,
        this.autofillHints,
        this.minLines,
        this.textAlign,
        this.contentPadding,
        this.textInputAction,
        this.disabledBgColor,
        this.isMob = false,
        this.focusNode})
      : super(key: key);

  @override
  State<TextFieldPrimaryV2> createState() => _TextFieldPrimaryV2State();
}

class _TextFieldPrimaryV2State extends State<TextFieldPrimaryV2> {
  bool isDatePicker = false;

  @override
  void initState() {
    super.initState();
    isDatePicker = widget.isDatePicker ?? false;
    print("widget.isDatePicker>>> $isDatePicker");
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isLabelNeeded ?? true) ...[
            Row(
              children: [
                Text(
                  widget.label ?? widget.hint,
                  style: Get.textTheme.titleMedium!.copyWith(
                          fontSize: 14,
                          // color: ThemeConstant.COLOR_HEADING,
                          height: 20/14,
                          fontWeight: FontWeight.w500),
                ),
                (widget.isMandatory ?? false)
                    ? Text(
                  '*',
                  style: AppTheme.textThemeV2.titleMedium!.copyWith(
                          fontSize: 13,
                          color: ThemeConstant.ERROR_WARNING,
                          fontWeight: FontWeight.w600),
                )
                    : const SizedBox.shrink(),
              ],
            ),
            widget.isMob ? vSpacer(8) : CustomSpacers.height6,
          ],
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                if (widget.onTap != null) {
                  widget.onTap!();
                }
              },
              child: widget.maxLines != null
                  ? TextFormField(
                enabled: widget.enabled ?? true,
                controller: widget.controller,
                validator: widget.validator,
                autofillHints: widget.autofillHints ?? [],
                textAlign: widget.textAlign ?? TextAlign.start,
                onChanged: (value) {
                  if (widget.onChanged != null) {
                    widget.onChanged!(value);
                  }
                },
                onTap: widget.onTap,
                focusNode: widget.focusNode,
                keyboardType: widget.keyboardType,
                maxLength: widget.maxLetterLength,
                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                    fontSize: 14, fontWeight: FontWeight.w400,
                    color: widget.enabled != null && !widget.enabled! ? ThemeConstant.COLOR_TEXT_PLACEHOLDER : Colors.black
                ),
                onFieldSubmitted: (value) {
                  if (widget.onEnterPress != null) {
                    widget.onEnterPress!(value);
                  }
                },
                maxLines: widget.maxLines,
                minLines: widget.minLines,
                inputFormatters: widget.arrTextInputFormatter,
                decoration: InputDecoration(
                    contentPadding: widget.contentPadding ??const EdgeInsets.symmetric(horizontal: 16,vertical: 16),
                    counterText: "",
                    // labelText: widget.hint,
                    hintText: widget.hint,
                    hintStyle: AppTheme.textThemeV2.titleMedium!.copyWith(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                        color: ThemeConstant.COLOR_TEXT_PLACEHOLDER
                    ),
                    labelStyle: AppTheme.textThemeV2.titleMedium!
                        .copyWith(color: ThemeConstant.COLOR_TEXT_PLACEHOLDER, fontSize: 10),
                    // suffix: widget.suffix ?? SizedBox.shrink(),
                    filled: true,
                    fillColor: (!isDatePicker)
                        ? (widget.enabled != null &&
                        widget.enabled! == false)
                        ? widget.disabledBgColor ??
                        Color(0xFFF2F2F2)
                        : Colors.white
                        : Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: (widget.isDatePicker ?? false)
                            ? Colors.white
                            : ThemeConstant.COLOR_BORDER,
                        width: 1.0,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: (widget.isDatePicker ?? false)
                            ? Colors.white
                            : ThemeConstant.COLOR_BORDER,
                        width: 1.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide:
                      BorderSide(color: ThemeConstant.COLOR_PRESSED, width: 1),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.0,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.0,
                      ),
                    ),
                    suffixIcon: widget.suffixIcon),
              )
                  : SizedBox(
                // height: 48,
                child: TextFormField(
                  enabled: widget.enabled ?? true,
                  controller: widget.controller,
                  validator: widget.validator,
                  focusNode: widget.focusNode,
                  autofillHints: widget.autofillHints ?? [],
                  onChanged: (value) {
                    if (widget.onChanged != null) {
                      widget.onChanged!(value);
                    }
                  },
                  keyboardType: widget.keyboardType,
                  style: AppTheme.textThemeV2.titleMedium!.copyWith(
                      fontSize: 14, fontWeight: FontWeight.w400,
                    color: widget.enabled != null && !widget.enabled! ? ThemeConstant.COLOR_TEXT_PLACEHOLDER : Colors.black
                  ),
                  onFieldSubmitted: (value) {
                    if (widget.onEnterPress != null) {
                      widget.onEnterPress!(value);
                    }
                  },
                  textAlign: widget.textAlign ?? TextAlign.start,
                  maxLines: 1,
                  inputFormatters: widget.arrTextInputFormatter,
                  decoration: InputDecoration(
                      contentPadding:
                      widget.contentPadding ?? EdgeInsets.only(top: 18,bottom: 18, left: 20, right: 20),
                      counterText: "",
                      // labelText: widget.hint,
                      hintText: widget.hint,
                      hintStyle: Get.textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.w400,
                          color: ThemeConstant.COLOR_TEXT_PLACEHOLDER),
                      labelStyle: AppTheme.textThemeV2.titleMedium!
                          .copyWith(color: ThemeConstant.COLOR_TEXT_PLACEHOLDER),
                      // suffix: widget.suffix ?? SizedBox.shrink(),
                      filled: true,
                      fillColor: (!isDatePicker)
                          ? (widget.enabled != null &&
                          widget.enabled! == false)
                          ? widget.disabledBgColor ??
                          Color(0xFFF2F2F2)
                          : Colors.white
                          : Colors.white,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                        BorderSide(color: ThemeConstant.COLOR_ENABLED, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: ThemeConstant.COLOR_BORDER,
                          width: 1.0,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: ThemeConstant.COLOR_BORDER,
                          width: 1.0,
                        ),
                      ),
                      suffixIcon: widget.suffixIcon),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
