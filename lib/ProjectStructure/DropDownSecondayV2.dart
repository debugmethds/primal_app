import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'Spacers.dart';

class DropDownSecondaryV2 extends StatelessWidget {
  final dynamic value;
  final List typeList;
  final Function(dynamic) onChanged;
  final String? title;
  final List<Widget>? suffixIconList;
  final bool? mandatory;
  final double? height;
  final bool disable;
  final Color? borderColor;

  const DropDownSecondaryV2(
      {super.key,
        required this.value,
        required this.typeList,
        this.suffixIconList,
        required this.onChanged,
        this.mandatory,
        this.height,
        this.borderColor,
        this.title,this.disable = false});

  /// Check if text will overflow given a max width
  bool _isTextOverflowing(String text, double maxWidth) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: 16.0)),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    return textPainter.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title != null
            ? (mandatory??false)?
        Row(
          children: [
            Text(
              title!,
              style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: 14,
                  color: ThemeConstant.COLOR_TEXT_HEADING,
                  fontWeight: FontWeight.w400),
            ),
            hSpacer(2),
            Text(
              '*',
              style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: 14,
                  color: Colors.red,
                  fontWeight: FontWeight.w400),
            )
          ],
        )
            :Text(
          title!,
          style: theme.textTheme.titleMedium!.copyWith(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.w400),
        ):
        const SizedBox.shrink(),
        title != null ? CustomSpacers.height6 : Container(),
        Container(
          height: height??52,
          decoration: BoxDecoration(
              color: disable? ThemeConstant.COLOR_DISABLED: Colors.white,
              border: Border.all(color: borderColor ?? ThemeConstant.COLOR_BORDER),
              borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: DropdownButton(
                  isExpanded: true,
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(8),
                  dropdownColor: Colors.white,
                  focusColor: Colors.transparent,
                  icon: const Padding(
                    padding: EdgeInsets.only(right: 8.0),
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  value: value,
                  onChanged: disable? null: onChanged,
                  items: typeList.map((dropDownItem) {
                    bool isOverflowing = _isTextOverflowing(dropDownItem, 400);
                    return DropdownMenuItem(
                      value: dropDownItem,
                      child: isOverflowing
                          ? Tooltip(
                        message: dropDownItem,
                        child: Text(
                          dropDownItem,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              fontWeight: FontWeight.w500),
                        ),
                      ):Text(
                        dropDownItem,
                        style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            fontWeight: FontWeight.w500),
                      ),
                    );
                  },
                  ).toList(),
                ),
              ),
            ],
          ),
        ),

      ],
    );
  }
}


class DropDownNewTheme extends StatelessWidget {
  final dynamic value;
  final List typeList;
  final Function(dynamic) onChanged;
  final String? title;
  final List<Widget>? suffixIconList;
  final bool? mandatory;
  final double? height;
  final double? width;
  final EdgeInsets? contentPadding;
  final bool disable;
  final Color? borderColor;
  final bool? isChanged;
  final String? hint;
  final bool? showSelectedMenuItemBgColor;

  const DropDownNewTheme(
      {super.key,
        required this.value,
        required this.typeList,
        this.suffixIconList,
        this.width,
        this.contentPadding,
        required this.onChanged,
        this.mandatory,
        this.height,
        this.isChanged,
        this.borderColor,
        this.title,this.disable = false,
        this.hint,
        this.showSelectedMenuItemBgColor});

  /// Check if text will overflow given a max width
  bool _isTextOverflowing(String text, double maxWidth) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: 16.0)),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    return textPainter.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title != null
            ? (mandatory??false)?
        Row(
          children: [
            Text(
              title!,
              style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: 14,
                  color: ThemeConstant.COLOR_HEADING,
                  height: 20/14,
                  fontWeight: FontWeight.w400),
            ),
            hSpacer(2),
            Text(
              '*',
              style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: 14,
                  color: ThemeConstant.ERROR_WARNING,
                  fontWeight: FontWeight.w400),
            )
          ],
        )
            :Text(
          title!,
          style: theme.textTheme.titleMedium!.copyWith(
              fontSize: 14,
              color: ThemeConstant.COLOR_HEADING,
              height: 20/14,
              fontWeight: FontWeight.w400),
        ):
        const SizedBox.shrink(),
        title != null ? CustomSpacers.height6 : Container(),

        Container(
          width: width?? Get.width,
          // padding: EdgeInsets.symmetric(horizontal: 20,vertical: 18),
          // height: height??52,
          decoration: BoxDecoration(
              color: disable? ThemeConstant.COLOR_BORDER: Colors.white,
              border: Border.all(color: isChanged??false?ThemeConstant.COLOR_HEADING : ThemeConstant.COLOR_BORDER),
              borderRadius: BorderRadius.circular(8)),
          child: DropdownButton2<String>(
            isExpanded: true,
             underline: const SizedBox(),
            value: value,
            onChanged: disable? null: onChanged,
            hint: Text(
              hint??'Select Country',
              style: AppTheme.textThemeV2.titleMedium!.copyWith(
                color: ThemeConstant.COLOR_TEXT_PLACEHOLDER,
                fontWeight: FontWeight.w400,
                fontSize: 16,
              ),
            ),
            items: typeList.map((code) {
              return DropdownMenuItem<String>(
                value: code,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    splashColor: const Color(0xffF2F2F2),
                    highlightColor: const Color(0xffF2F2F2),
                    child: Container(
                      width: width??double.infinity,
                      // padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        code,
                        style: AppTheme.textThemeV2.titleMedium!.copyWith(
                          color: ThemeConstant.COLOR_HEADING,
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),

            style: AppTheme.textThemeV2.titleMedium!.copyWith(
              color: isChanged??false
                 ?ThemeConstant.COLOR_HEADING
                  : ThemeConstant.COLOR_TEXT_PLACEHOLDER,
              fontWeight: FontWeight.w400,
              fontSize: 16,
            ),
            buttonStyleData: ButtonStyleData(
              // height: 50,
              width: double.infinity,
              padding: contentPadding??EdgeInsets.symmetric(horizontal: 20,vertical: 6),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(Icons.keyboard_arrow_down_sharp, color: Colors.black),
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 500,
              width: width??MediaQuery.of(context).size.width - 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color:  Colors.white,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 0),
                  ),
                ],
              ),
              elevation: 4,
              offset: const Offset(0, -8),
            ),
            menuItemStyleData: MenuItemStyleData(
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: 16),
                selectedMenuItemBuilder: (context, child){
                  return Container(
                    child: child,
                    color: (showSelectedMenuItemBgColor??false) ? Color(0xFFF2F2F2) : Colors.white
                  );
                }
            ),
          ),
        ),

      ],
    );
  }
}


