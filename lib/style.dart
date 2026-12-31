import 'package:flutter/material.dart';

const steppe = 'assets/steppe.png';
const violet = Color(0xff6345d2);
const ink = Color(0xff1c1a2a);
const muted = Color(0xff666579);
const paper = Color(0xfff6f6fa);
const tint = Color(0xffeeebfc);
const serif = TextStyle(
  fontFamily: 'NotoSerif',
  fontWeight: FontWeight.bold,
  letterSpacing: -.65,
  height: 1.24,
  color: ink,
);
const label = TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: ink);
const caption = TextStyle(fontSize: 13, color: muted);

final journeyTheme = ThemeData(
    fontFamily: 'NotoSans',
    colorScheme: ColorScheme.fromSeed(seedColor: violet, primary: violet),
    scaffoldBackgroundColor: paper,
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 54),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      textStyle: label.copyWith(fontFamily: 'NotoSans', fontSize: 16),
      foregroundColor: Colors.white,
      backgroundColor: violet,
      disabledBackgroundColor: const Color(0xffe7e7ef),
      disabledForegroundColor: muted,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    )));

class RoundButton extends StatelessWidget {
  const RoundButton(this.icon, this.tooltip, this.onPressed, {super.key});
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
            backgroundColor: Colors.white, foregroundColor: ink),
        onPressed: onPressed,
        icon: Icon(icon, size: 21),
      );
}
