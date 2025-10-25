import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:url_strategy/url_strategy.dart';

import 'MyApp.dart';
import 'Utils/FlavorConfig.dart';
import 'Utils/InitAll.dart';
import 'Utils/UrlConfig.dart';


void main() async {
  FlavorConfig(UrlConfig.uat);
  await InitializeAll().initAll();
  setPathUrlStrategy();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenProtector.preventScreenshotOn();
  runApp(MyApp());
}