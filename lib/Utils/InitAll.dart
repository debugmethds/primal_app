import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';


class InitializeAll {
  Future<void> initAll() async {
    WidgetsFlutterBinding.ensureInitialized();
    PreferenceManager().storage;
  }






}