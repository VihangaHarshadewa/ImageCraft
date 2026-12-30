import 'package:flutter/material.dart';
import 'common.dart';

class SliderLabels extends StatelessWidget {
  final String left, right;
  const SliderLabels(this.left, this.right, {super.key});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(left), Text(right)],
      );
}
