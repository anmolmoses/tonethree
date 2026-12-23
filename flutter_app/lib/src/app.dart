import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

class ToneThreeApp extends StatelessWidget {
  const ToneThreeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToneThree',
      debugShowCheckedModeBanner: false,
      theme: buildToneThreeTheme(),
      home: const HomeScreen(),
    );
  }
}
