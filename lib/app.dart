import 'package:flutter/material.dart';

import 'core/navigation/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';

class CatLadyApp extends StatelessWidget {
  const CatLadyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Cat Lady',
    theme: AppTheme.light,
    home: const HomeScreen(),
    initialRoute: AppRoutes.home,
  );
}
