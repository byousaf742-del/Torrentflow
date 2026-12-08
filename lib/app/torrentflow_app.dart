import 'package:flutter/material.dart';

import '../shared/screens/home_screen.dart';

class TorrentFlowApp extends StatelessWidget {
  const TorrentFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2979FF);

    return MaterialApp(
      title: 'TorrentFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        cardTheme: const CardThemeData(
          color: Color(0xFF1C1C1E),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF141414),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF141414),
          indicatorColor: primaryColor.withAlpha(50),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFF2C2C2E),
          thickness: 1,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
