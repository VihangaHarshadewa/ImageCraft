import 'package:flutter/material.dart';
import 'common.dart';

class StatusView extends StatelessWidget {
  final IconData icon;
  final String title, message;
  final Widget? extra;
  const StatusView(this.icon, this.title, this.message, {super.key, this.extra});
  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
              color: scheme(context).secondaryContainer, borderRadius: BorderRadius.circular(28)),
          child: Icon(icon, size: 36, color: scheme(context).onSecondaryContainer),
        ),
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        if (extra != null) extra!,
      ]);
}
