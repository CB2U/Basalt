import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/shared/theme/app_theme.dart';
import 'src/features/editor/presentation/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: BasaltApp()));
}

class BasaltApp extends StatelessWidget {
  const BasaltApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basalt',
      theme: AppTheme.oledDarkTheme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
