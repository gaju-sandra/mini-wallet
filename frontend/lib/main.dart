import 'package:flutter/material.dart';

import 'landing_page.dart';
import 'theme.dart';

void main() => runApp(const MiniWalletApp());

class MiniWalletApp extends StatelessWidget {
  const MiniWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Wallet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green),
        scaffoldBackgroundColor: cream,
      ),
      home: const LandingPage(),
    );
  }
}