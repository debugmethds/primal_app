import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/ThemeConstant.dart';

class StatusBarLightWidget extends StatefulWidget {
  final Widget layout;
  const StatusBarLightWidget({required this.layout, super.key});

  @override
  State<StatusBarLightWidget> createState() => _StatusBarLightWidgetState();
}

class _StatusBarLightWidgetState extends State<StatusBarLightWidget> {
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: widget.layout,
    );
  }
}


class StatusBarDarkWidget extends StatefulWidget {
  final Widget layout;
  const StatusBarDarkWidget({required this.layout, super.key});

  @override
  State<StatusBarDarkWidget> createState() => _StatusBarDarkWidgetState();
}

class _StatusBarDarkWidgetState extends State<StatusBarDarkWidget> {
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: ThemeConstant.COLOR_ENABLED,
        statusBarIconBrightness: Brightness.light,
      ),
      child: widget.layout,
    );
  }
}


