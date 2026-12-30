import 'package:flutter/material.dart';
import 'common.dart';

class BottomNav extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;
  const BottomNav(this.selected, this.onTap, {super.key});

  static const items = [
    (AppIcons.home_outlined, 'Home'),
    (AppIcons.image_outlined, 'Gallery'),
    (AppIcons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = scheme(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Row(children: [
          for (final (i, (icon, label)) in items.indexed)
            Expanded(
              child: Material(
                color: i == selected ? s.secondaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(icon, color: i == selected ? s.onSecondaryContainer : s.onSurfaceVariant),
                      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
