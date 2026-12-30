import 'package:flutter/material.dart';
import 'common.dart';

class Heading extends StatelessWidget {
  final String text;
  final String? trailing;
  const Heading(this.text, {super.key, this.trailing});
  const Heading.inline(this.text, {super.key}) : trailing = null;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 10),
        child: Row(mainAxisSize: trailing == null ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
          if (trailing != null)
            Text(trailing!, style: TextStyle(color: scheme(context).primary, fontWeight: FontWeight.w700)),
        ]),
      );
}
