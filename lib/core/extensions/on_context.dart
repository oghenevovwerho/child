import 'package:flutter/material.dart';

extension BuildContextUtils on BuildContext {
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
