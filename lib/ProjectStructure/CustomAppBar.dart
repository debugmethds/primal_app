import 'package:flutter/material.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'CustomNavigator.dart';
import 'Spacers.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onBack;
  final bool showDivider;
  final String? title;
  final Widget? rightWidget;
  final Widget? primaryWidget;
  final bool showBackButton;
  final bool? showAppBarShadow;
  final int colorCode;
  final bool? showLowIntensityAppBarShadow;

  const CustomAppBar({
    Key? key,
    this.onBack,
    this.title,
    this.rightWidget,
    this.colorCode=0XFFFFFFFF,
    this.showDivider = true,
    this.showBackButton = true,
    this.primaryWidget,
    this.showAppBarShadow,
    this.showLowIntensityAppBarShadow = false,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.only(left: 4),
        // color: Color(colorCode),
        decoration: showDivider?BoxDecoration(
          color: Color(colorCode),
          boxShadow: showAppBarShadow == null ? [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              offset: const Offset(0, 3),
              blurRadius: 2,
            )
          ] : null,
        ):null,
        child: Padding(
          padding: const EdgeInsets.only(top: 16,bottom: 8,right: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if(showBackButton)...[
                      IconButton(
                        icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 24,
                            color: ThemeConstant.COLOR_HEADING),
                        onPressed: onBack ?? () => CustomNavigator.pop(),
                      ),
                
                    ],
                    showBackButton ? CustomSpacers.width4 : SizedBox.shrink(),
                    if(title != null )...[
                      Flexible(
                        child: Text(
                          title??"",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              height: 28/22,
                          ),
                        ),
                      ),
                      CustomSpacers.width8
                    ]else...[
                      primaryWidget??Container()

                    ],
                  ],
                ),
              ),
              rightWidget??Container()
            ],
          ),
        ),
      ),
    );

  }
}
