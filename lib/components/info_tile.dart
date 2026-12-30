import 'package:flutter/material.dart';
import 'common.dart';

class Tile extends StatelessWidget {
  final Widget leading;
  final String title, subtitle;
  final VoidCallback? onTap;
  const Tile(this.leading, this.title, this.subtitle, {super.key, this.onTap});
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 4),
        color: scheme(context).surfaceContainer,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: scheme(context).outlineVariant)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          horizontalTitleGap: 8,
          minLeadingWidth: 0,
          leading: leading,
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11)),
          onTap: onTap,
          trailing: onTap != null && leading is Picture ? const Icon(AppIcons.chevron_right, size: 20) : null,
        ),
      );
}
