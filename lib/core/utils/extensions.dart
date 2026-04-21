import 'dart:developer' as dev;

import 'package:flutter/material.dart';

extension DeveloperUtils on Object? {
  void get print {
    dev.log(toString());
  }
}

extension BuildContextUtils on BuildContext {
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
