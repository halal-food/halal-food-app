import 'package:flutter/material.dart';

import '../main_navigation.dart';

class AppRouter {
  static const home = '/';

  static final routes = <String, WidgetBuilder>{
    home: (_) => const MainNavigation(),
  };
}