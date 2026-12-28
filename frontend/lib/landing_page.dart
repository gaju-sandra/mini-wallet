import 'package:flutter/material.dart';

import 'main_screen.dart';
import 'theme.dart';

// The first screen: a full picture and one button
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/hero.jpg',
            fit: BoxFit.cover,
            semanticLabel: 'Smiling market seller holding a phone',
            // Shows a plain green screen if the picture is missing
            errorBuilder: (context, error, stackTrace) => const ColoredBox(color: green),
          ),
          // Makes the bottom darker so the white text is easy to read
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, dark],
                stops: [0.45, 0.85],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Mini Wallet',
                    style: TextStyle(color: yellow, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Send money in seconds',
                    style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pay at the market or help family. See the fee before you send.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: yellow,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(0, 54),
                    ),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const MainScreen()),
                      );
                    },
                    child: const Text('Start', style: TextStyle(fontSize: 17)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}