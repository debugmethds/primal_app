import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';

import '../Utils/ThemeConstant.dart';

class CustomTypeAheadWidgetV2<T> extends StatefulWidget {
  final Widget Function(BuildContext, T) itemBuilder;
  final void Function(T) onSelected;
  final FutureOr<List<T>> Function(String search) suggestionsCallback;
  final TextEditingController textEditingController;
  final Widget? suffixIcon;
  final Duration? debounceDuration;
  final String hintText;
  final Function(String)? onChanged;
  final FocusNode? focusNode;
  final SuggestionsController<T>? suggestionsController;
  final Color? borderColor;
  final String? Function(String?)? validator;
  final bool? autofocus;
  final bool readOnly;
  final TextStyle? hintTextStyle;

  const CustomTypeAheadWidgetV2(
      {super.key,
        required this.itemBuilder,
        required this.onSelected,
        required this.suggestionsCallback,
        required this.textEditingController,
        this.suffixIcon,
        this.debounceDuration = const Duration(milliseconds: 100),
        required this.hintText, this.onChanged, this.suggestionsController,this.focusNode,
        this.borderColor,
        this.validator,
        this.autofocus,
        this.readOnly = false,
        this.hintTextStyle
      });

  @override
  State<CustomTypeAheadWidgetV2<T>> createState() => _CustomTypeAheadWidgetV2State<T>();
}

class _CustomTypeAheadWidgetV2State<T> extends State<CustomTypeAheadWidgetV2<T>> {
  late SuggestionsController<T> suggestionsController;
  @override
  void initState() {
    suggestionsController = widget.suggestionsController?? SuggestionsController<T>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return TypeAheadField<T>(
      itemBuilder: (context, val)=>Container(
        color: Colors.white,
        child: suggestionsItemBuilder(context, val),
      ),
      debounceDuration: widget.debounceDuration,
      hideOnEmpty: true,
      suggestionsController: widget.suggestionsController,
      onSelected: widget.onSelected,
      suggestionsCallback: widget.suggestionsCallback,
      focusNode: widget.focusNode,
      hideKeyboardOnDrag: true,
      builder: (context, controller, focusNode) {
        return TextFormField(
          controller: widget.textEditingController,
          focusNode: focusNode,
          autofocus: widget.autofocus ?? false,
          validator: widget.validator,
          onChanged: (value) {
            if (widget.onChanged != null) {
              widget.onChanged!(value);
            }
          },
          style: theme.textTheme.titleMedium!.copyWith(
              fontSize: 14, fontWeight: FontWeight.w500),
          textAlign: TextAlign.start,
          maxLines: 1,
          readOnly: widget.readOnly,
          decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20,vertical: 16),

              counterText: "",
              // labelText: widget.hint,
              hintText: widget.hintText,
              hintStyle: widget.hintTextStyle ?? theme.textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600),
              labelStyle: theme.textTheme.titleMedium!
                  .copyWith(color: Colors.grey),
              // suffix: widget.suffix ?? SizedBox.shrink(),
              filled: true,
              fillColor: Colors.white,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                BorderSide(color: ThemeConstant.COLOR_PRESSED, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: widget.borderColor ?? ThemeConstant.COLOR_BORDER,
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
        );
      },
      controller: widget.textEditingController,
      loadingBuilder: (context) => widget.textEditingController.text.isNotEmpty ?
      Container(
        height: Get.height,
        width: Get.width,
        color: Colors.white,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ) : const SizedBox.shrink(),
    );
  }

  Widget suggestionsItemBuilder(BuildContext context, T value){
    return widget.itemBuilder(context, value);
  }
}

