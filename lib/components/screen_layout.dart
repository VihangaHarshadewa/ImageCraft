import 'package:flutter/material.dart';
import 'common.dart';

class Screen extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? bottom, action;
  const Screen(this.title, this.children, {super.key, this.bottom, this.action});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), actions: [
          if (action != null) Padding(padding: const EdgeInsets.only(right: 20), child: action),
        ]),
        body: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: children),
        bottomNavigationBar: bottom == null
            ? null
            : SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: bottom)),
      );
}
