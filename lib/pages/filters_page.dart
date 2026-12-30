import 'dart:typed_data';
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../components/common.dart';
import '../services/image_ops.dart';

class FiltersPage extends StatefulWidget {
  final Uint8List bytes;
  const FiltersPage(this.bytes, {super.key});
  @override
  State<FiltersPage> createState() => _FiltersPageState();
}

class _FiltersPageState extends State<FiltersPage> {
  static const names = ['Original', 'Golden', 'Cool', 'Mono'];
  static const m = <List<double>>[
    [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0],
    [1.15, 0, 0, 0, 8, 0, 1.03, 0, 0, 2, 0, 0, .8, 0, 0, 0, 0, 0, 1, 0],
    [.85, 0, 0, 0, 0, 0, .98, 0, 0, 0, 0, 0, 1.18, 0, 8, 0, 0, 0, 1, 0],
    [.21, .72, .07, 0, 0, .21, .72, .07, 0, 0, .21, .72, .07, 0, 0, 0, 0, 0, 1, 0],
  ];
  int selected = 1;
  double amount = .65;

  ColorFilter filter(int i, double t) =>
      ColorFilter.matrix([for (var k = 0; k < 20; k++) lerpDouble(m[0][k], m[i][k], t)!]);

  @override
  Widget build(BuildContext context) => Screen('Filters', [
        SizedBox(
            height: 340,
            child: ColorFiltered(colorFilter: filter(selected, amount), child: Image.memory(widget.bytes))),
        Heading('Presets', trailing: '${names[selected]} selected'),
        Row(spacing: 8, children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selected = i),
                child: Column(children: [
                  Container(
                    height: 72,
                    width: double.infinity,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 2, color: i == selected ? scheme(context).primary : Colors.transparent)),
                    child: ColorFiltered(
                        colorFilter: filter(i, 1),
                        child: Image.memory(widget.bytes, fit: BoxFit.cover, cacheWidth: 200)),
                  ),
                  Text(names[i]),
                ]),
              ),
            ),
        ]),
        Heading('Intensity', trailing: '${(amount * 100).round()}%'),
        Slider(value: amount, onChanged: (v) => setState(() => amount = v)),
        const SliderLabels('Subtle', 'Full effect'),
      ],
          bottom: CustomButton('Apply filter', () async {
            final out = await render(widget.bytes, filter: filter(selected, amount));
            if (context.mounted) Navigator.pop(context, out);
          }));
}
