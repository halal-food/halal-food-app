import 'package:flutter/material.dart';

import 'main_navigation.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const HalalFoodApp());
}

class HalalFoodApp extends StatelessWidget {
  const HalalFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Halal Food',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      home: const MainNavigation(),
    );
  }
}