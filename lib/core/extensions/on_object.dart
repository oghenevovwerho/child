import 'dart:developer' as dev;

extension DeveloperUtils on Object? {
  void get print {
    dev.log(toString());
  }
}
