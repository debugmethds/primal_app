
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';
import 'package:get/get.dart';

class CustomDropDownButtonV2<T> extends StatelessWidget {
  final dynamic value;
  final List<T> typeList;
  final Function(dynamic) onChanged;
  final String? title;
  final List<Widget>? suffixIconList;
  final List<Widget>? prefixIconList;
  final String? label;
  final Widget? customButton;
  final double? height;
  final double? optionMenuMaxHeight;
  final Offset? offset;
  final TextStyle? selectedTextStyle;
  final TextStyle? titleStyle;
  final double? width;
  final BoxDecoration? decoration;
  final Color? iconColor;
  final Color? borderColor;
  final bool noLeftPadding;
  final Alignment? alignment;
  final bool arrowCloser;
  final bool needSpacer;
  final bool isMob;
  final bool? isMandatory;
  final Color? dropdownStyleBgColor;

  CustomDropDownButtonV2(
      {super.key,
        required this.value,
        required this.typeList,
        required this.onChanged,
        this.suffixIconList,
        this.prefixIconList,
        this.title,
        this.label,
        this.customButton,
        this.height,
        this.offset,
        this.optionMenuMaxHeight,
        this.selectedTextStyle,
        this.width,
        this.decoration,
        this.iconColor,
        this.borderColor,
        this.noLeftPadding = false,
        this.alignment,
        this.arrowCloser = false,
        this.needSpacer = false,
        this.titleStyle,
        this.isMandatory,
        this.isMob = false,
        this.dropdownStyleBgColor
      });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          (isMandatory??false) ?
          Row(
              children: [
                Text(
                  title ?? "",
                  style: Get.textTheme.titleMedium!.copyWith(
                    fontSize: 12
                  ),
                ),
                Text(
                  '*',
                  style: theme.textTheme.titleMedium!.copyWith(
                      fontSize: 1,
                      color: Colors.red,
                      fontWeight: FontWeight.w400),
                )
              ]
          ) :
          Text(
            title ?? "",
            style: Get.textTheme.titleMedium!.copyWith(
                fontSize: 12
            ),
          ),
          isMob?vSpacer(8):CustomSpacers.height4,
        ],
        Container(
          height: height ?? 52,
          decoration: decoration ??
              BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: borderColor ?? Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              SizedBox(
                width: noLeftPadding ? 0 : 20,
              ),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton2<T>(
                    menuItemStyleData: MenuItemStyleData(
                        selectedMenuItemBuilder: (context, child){
                          return Container(
                            child: child,
                            color: Colors.white,
                          );
                        }
                    ),
                    isExpanded: true,
                    customButton: customButton ??
                        Row(
                          children: [
                            arrowCloser
                                ? Flexible(
                                child: Text(
                                  "${label ?? value}",
                                  style: selectedTextStyle != null
                                      ? selectedTextStyle!.copyWith(
                                      overflow: TextOverflow.ellipsis)
                                      : theme.textTheme.titleSmall?.copyWith(
                                    overflow: TextOverflow.ellipsis,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400
                                  ),
                                ))
                                : Expanded(
                              child: Text(
                                "${label ?? value}",
                                style: selectedTextStyle != null
                                    ? selectedTextStyle!.copyWith(
                                    color: value == null?Colors.grey.shade400:Colors.black, // to show placeholder text in gray color
                                    overflow: TextOverflow.ellipsis)
                                    : theme.textTheme.titleSmall
                                    ?.copyWith(
                                  overflow: TextOverflow.ellipsis,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400
                                ),
                              ),
                            ),
                            Container(
                              width: 12,
                              margin: EdgeInsets.only(right: 24,left: 10),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color:iconColor ?? Colors.black,
                              )
                            ),
                          ],
                        ),
                    items: typeList.map(
                          (T? location) {
                        return DropdownMenuItem<T>(
                          value: location,
                          child: SizedBox(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                prefixIconList?[typeList.indexOf(location!)] ??
                                    SizedBox.shrink(),
                                Expanded(
                                  child: Align(
                                    alignment:
                                    alignment ?? Alignment.centerLeft,
                                    child: Text(
                                      location!.toString(),
                                      style: selectedTextStyle ??
                                          const TextStyle(
                                              fontSize: 16,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w400),
                                    ),
                                  ),
                                ),
                                needSpacer? Spacer() : SizedBox.shrink(),
                                Row(
                                  children: [
                                    suffixIconList?[
                                    typeList.indexOf(location)] ??
                                        SizedBox.shrink(),
                                    CustomSpacers.width10,
                                  ],
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ).toList(),
                    value: value,
                    style: selectedTextStyle,
                    onChanged: (T? val) {
                      onChanged(val);
                    },
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: optionMenuMaxHeight??200,
                      width: width,
                      padding: EdgeInsets.zero,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: dropdownStyleBgColor ?? ThemeConstant.COLOR_BACKGROUND_LIGHT,
                      ),
                      offset: offset ?? const Offset(-50, -10),
                      scrollbarTheme: ScrollbarThemeData(
                        radius: const Radius.circular(40),
                        thickness: MaterialStateProperty.all<double>(6),
                        thumbVisibility: MaterialStateProperty.all<bool>(true),
                      ),
                    ),
                  ),

                  // underline: const SizedBox(),
                  // value: value,
                  // onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
