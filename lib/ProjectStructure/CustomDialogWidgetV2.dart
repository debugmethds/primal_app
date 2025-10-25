import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Utils/ThemeConstant.dart';
import 'BorderButtonV2Medium.dart';
import 'CustomNavigator.dart';
import 'PrimaryButtonV2Medium.dart';
import 'Spacers.dart';
import 'TextFieldPrimaryV2.dart';

class CustomDialogWidgetV2 extends StatefulWidget {
  final Widget? icon;
  final String? title;
  final String? description;
  final String? primaryButtonText;
  final String? secondaryButtonText;
  final String? textButtonText;
  final Function()? onPrimaryTap;
  final Function()? onSecondaryTap;
  final Function()? onTextButtonTap;
  final TextEditingController? textFieldController;
  final String? hint;
  final int? maxline;
  final bool? isLabelNeeded;



  const CustomDialogWidgetV2({
    Key? key,
    this.icon,
    this.title,
    this.description,
    this.primaryButtonText,
    this.secondaryButtonText,
    this.textButtonText,
    required this.onPrimaryTap,
    this.onSecondaryTap,
    this.onTextButtonTap,
    this.hint,
    this.isLabelNeeded,
    this.maxline,
    this.textFieldController
  }) : super(key: key);

  @override
  State<CustomDialogWidgetV2> createState() => _CustomDialogWidgetV2State();
}

class _CustomDialogWidgetV2State extends State<CustomDialogWidgetV2> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // Hide keyboard on tap outside
        CustomNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: Colors.black.withOpacity(0.3),
        resizeToAvoidBottomInset: true, // important for keyboard push-up
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        SizedBox(height: 42, width: 42, child: widget.icon),
                        CustomSpacers.height16,
                      ],
                      if (widget.title != null)
                        Text(
                          widget.title!,
                          textAlign: TextAlign.center,
                          style: Get.textTheme.titleMedium!.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: ThemeConstant.COLOR_TEXT_HEADING,
                          ),
                        ),
                      if (widget.description != null) ...[
                        CustomSpacers.height16,
                        Text(
                          widget.description!,
                          textAlign: TextAlign.center,
                          style: Get.textTheme.titleMedium!.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: ThemeConstant.COLOR_TEXT_BODY,
                          ),
                        ),
                      ],
                      if (widget.textFieldController != null) ...[
                        CustomSpacers.height16,
                        TextFieldPrimaryV2(
                          controller: widget.textFieldController!,
                          hint: widget.hint ?? "",
                          isLabelNeeded: widget.isLabelNeeded ?? false,
                          maxLines: widget.maxline,
                        ),
                      ],
                      CustomSpacers.height16,
                      Column(
                        children: [
                          if (widget.primaryButtonText != null)
                            PrimaryButtonV2Medium(
                              onTap: widget.onPrimaryTap ?? () {},
                              buttonText: widget.primaryButtonText ?? "",
                            ),
                          if (widget.secondaryButtonText != null &&
                              widget.primaryButtonText != null)
                            vSpacer(16),
                          if (widget.secondaryButtonText != null)
                            BorderButtonV2Medium(
                              onTap: () => CustomNavigator.pop(),
                              buttonText: widget.secondaryButtonText ?? "",
                            ),
                        ],
                      ),
                      if (widget.textButtonText != null) ...[
                        CustomSpacers.height8,
                        TextButton(
                          onPressed: widget.onTextButtonTap,
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: ThemeConstant.COLOR_ENABLED,
                                  width: 1.0,
                                ),
                              ),
                            ),
                            padding: EdgeInsets.only(bottom: 1.0),
                            child: Text(
                              widget.textButtonText!,
                              textAlign: TextAlign.center,
                              style: Get.textTheme.titleMedium!.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: ThemeConstant.COLOR_ENABLED,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

  }
}
