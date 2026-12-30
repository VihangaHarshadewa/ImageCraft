import 'package:flutter/material.dart';
import 'common.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool tonal;
  const CustomButton(this.text, this.onPressed, {super.key, this.tonal = false});
  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w600));
    return tonal
        ? FilledButton.tonal(onPressed: onPressed, style: style, child: Text(text))
        : FilledButton(onPressed: onPressed, style: style, child: Text(text));
  }
}
