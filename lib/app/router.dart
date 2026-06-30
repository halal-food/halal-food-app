import 'package:flutter/material.dart';

import '../screens/main_screen.dart';

class AppRouter {
  static const home = '/';

  static final routes = <String, WidgetBuilder>{
    home: (_) => const MainScreen(),
  };
}