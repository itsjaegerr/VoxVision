import 'package:flutter/material.dart';

import 'theme.dart';
import 'ui/home_screen.dart';

class VoxVisionApp extends StatelessWidget {
  const VoxVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoxVision AI',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeScreen(),
    );
  }
}
