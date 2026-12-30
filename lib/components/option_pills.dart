import 'package:flutter/material.dart';
import 'common.dart';

class Pills extends StatelessWidget {
  final List<String> items;
  final int selected;
  final ValueChanged<int> onTap;
  const Pills(this.items, this.selected, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = scheme(context);
    return Row(spacing: 8, children: [
      for (final (i, t) in items.indexed)
        Expanded(
          child: OutlinedButton(
            onPressed: () => onTap(i),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              padding: EdgeInsets.zero,
              backgroundColor: i == selected ? s.secondaryContainer : s.surfaceContainer,
              foregroundColor: i == selected ? s.onSecondaryContainer : s.onSurface,
              side: BorderSide(color: i == selected ? s.secondaryContainer : s.outlineVariant),
            ),
            child: Text(t),
          ),
        ),
    ]);
  }
}
