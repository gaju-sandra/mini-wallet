import 'package:flutter/material.dart';

import '../models/models.dart';
import '../core/theme.dart';

// The big title at the top of a page
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      child: Text(text, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    );
  }
}

// A circle with a person's initials
class InitialsCircle extends StatelessWidget {
  const InitialsCircle(this.name, {super.key, this.size = 40});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFFCFE5DD),
      child: Text(
        initials(name),
        style: TextStyle(color: green, fontSize: size * 0.38, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// A small circle with a number
class CountCircle extends StatelessWidget {
  const CountCircle(this.count, {super.key, required this.color, required this.textColor});
  final int count;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      constraints: const BoxConstraints(minWidth: 26),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)),
      child: Text(
        '$count',
        style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// A green box on the home page
class InfoBox extends StatelessWidget {
  const InfoBox({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    required this.child,
    this.count,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Widget child;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: green,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 26,
                  child: Row(
                    children: [
                      Icon(icon, color: Colors.white, size: 22),
                      const Spacer(),
                      if (count != null)
                        CountCircle(count!, color: yellow, textColor: Colors.black),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(color: Color(0xFFCFE5DD), fontSize: 13)),
                const SizedBox(height: 6),
                // Makes the content smaller if it does not fit
                SizedBox(
                  height: 28,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A label on the left and a value on the right
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}