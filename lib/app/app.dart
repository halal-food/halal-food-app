import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'router.dart';

class HalalFoodApp extends StatelessWidget {
  const HalalFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Halal Food',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRouter.home,
      routes: AppRouter.routes,
    );
  }
}