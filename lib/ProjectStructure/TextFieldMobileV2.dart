import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';

import '../Utils/ThemeConstant.dart';

class TextFieldMobileV2 extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final String? label;
  final TextStyle? labelStyle;
  final TextStyle? textStyle;
  final Function? onEnterPress;
  final Function(String)? onChanged;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  // final Widget? suffix;
  final bool? enabled;
  final bool? isMandatory;
  final bool? isDatePicker;
  final bool? isLabelNeeded;
  final bool? isTextCapital;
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
  final Color? labelColor;
  final Color? borderColor;
  final  FocusNode? focusNode;

  const TextFieldMobileV2(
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
        this.isTextCapital = true,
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
        this.focusNode,
        this.labelColor,
        this.borderColor})
      : super(key: key);

  @override
  State<TextFieldMobileV2> createState() => _TextFieldMobileV2State();
}

class _TextFieldMobileV2State extends State<TextFieldMobileV2> {
  bool isDatePicker = false;

  @override
  void initState() {
    super.initState();
    isDatePicker = widget.isDatePicker ?? false;
    print("widget.isDatePicker>>> $isDatePicker");
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isLabelNeeded ?? true) ...[
          Row(
            children: [
              Text(
                widget.label ?? widget.hint,
                style: widget.labelStyle ??
                    theme.textTheme.titleMedium!.copyWith(
                        fontSize: 14,
                        color: widget.labelColor ?? ThemeConstant.COLOR_TEXT_HEADING,
                        fontWeight: FontWeight.w400,),
              ),
              (widget.isMandatory ?? false)
                  ? Text(
                '*',
                style: theme.textTheme.titleSmall!.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.w400, fontSize: 14),
              )
                  : const SizedBox.shrink(),
            ],
          ),
          vSpacer(6),
        ],
         TextFormField(
          enabled: widget.enabled ?? true,
          // enableInteractiveSelection: true,
          // toolbarOptions: ToolbarOptions(
          //   copy: false,
          //   cut: false,
          //   paste: false,
          //   selectAll: false,
          // ),
          controller: widget.controller,
          validator: widget.validator,
          focusNode: widget.focusNode,
          autofillHints: widget.autofillHints ?? [],
          textAlign: widget.textAlign ?? TextAlign.start,
          onChanged: (value) {
            if (widget.onChanged != null) {
              widget.onChanged!(value);
            }
          },
          keyboardType: widget.keyboardType ?? TextInputType.text,
          textCapitalization: (widget.isTextCapital ?? true) ? TextCapitalization.sentences : TextCapitalization.none,
          maxLength: widget.maxLetterLength,
          style: widget.textStyle ??
              theme.textTheme.titleMedium!
                  .copyWith(fontSize: 16, fontWeight: FontWeight.w400),
          onFieldSubmitted: (value) {
            if (widget.onEnterPress != null) {
              widget.onEnterPress!(value);
            }
          },
          maxLines: widget.maxLines,
          minLines: widget.minLines,

          textInputAction: widget.textInputAction,
          inputFormatters: widget.arrTextInputFormatter,
          decoration: InputDecoration(
              contentPadding:
              widget.contentPadding ?? const EdgeInsets.only(left: 20, right: 20, top: 18, bottom: 18),
              counterText: "",
              // labelText: widget.hint,
              hintText: widget.hint,
              hintStyle: theme.textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.w400,
                  color: ThemeConstant.COLOR_TEXT),
              labelStyle: theme.textTheme.titleMedium!
                  .copyWith(color: ThemeConstant.COLOR_TEXT_PLACEHOLDER),
              // suffix: widget.suffix ?? SizedBox.shrink(),
              filled: true,
              fillColor: (!isDatePicker)
                  ? (widget.enabled != null && widget.enabled! == false)
                  ? widget.disabledBgColor ??
                  Colors.grey.withOpacity(0.1)
                  : Colors.white
                  : Colors.white,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                    color: ThemeConstant.COLOR_ENABLED, width: 1),
              ),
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
                      : Colors.red,
                  width: 1.0,
                ),
              ),
              errorStyle: theme.textTheme.bodySmall!.copyWith(
                  color: ThemeConstant.COLOR_WARNING,
                  fontWeight: FontWeight.w400),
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
      ],
    );
  }
}
