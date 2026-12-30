import 'package:flutter/material.dart';
import 'common.dart';

class Panel extends StatelessWidget {
  final Widget child;
  const Panel({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: scheme(context).surfaceContainer,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: scheme(context).outlineVariant),
          ),
          child: SizedBox(
            width: double.infinity,
            child: Padding(padding: const EdgeInsets.all(14), child: child),
          ),
        ),
      );
}
