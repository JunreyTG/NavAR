import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../screens/landing_screen.dart';

class NavarApp extends StatelessWidget {
  const NavarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MSU-TCTO NavAR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LandingScreen(),
    );
  }
}
