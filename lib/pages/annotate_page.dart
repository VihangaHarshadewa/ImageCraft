import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../components/common.dart';
import '../services/image_ops.dart';

class AnnotatePage extends StatefulWidget {
  final Uint8List bytes;
  final bool text;
  const AnnotatePage(this.bytes, {super.key, this.text = false});
  @override
  State<AnnotatePage> createState() => _AnnotatePageState();
}

class _AnnotatePageState extends State<AnnotatePage> {
  static const colors = [Colors.white, Colors.black, Colors.red, Colors.amber];
  final marks = <(Color, String?, List<Offset>)>[];
  Color color = Colors.white;
  double? aspect;

  @override
  void initState() {
    super.initState();
    decode(widget.bytes).then((i) => setState(() => aspect = i.width / i.height));
  }

  void paint(Canvas c, Size s) {
    for (final (col, label, pts) in marks) {
      final p = [for (final o in pts) Offset(o.dx * s.width, o.dy * s.height)];
      if (label != null) {
        final t = TextPainter(
            text: TextSpan(text: label, style: TextStyle(color: col, fontSize: s.width / 14, fontWeight: FontWeight.bold)),
            textDirection: TextDirection.ltr)
          ..layout(maxWidth: s.width);
        t.paint(c, p.first);
      } else {
        final pen = Paint()
          ..color = col
          ..strokeWidth = s.width / 120
          ..strokeCap = StrokeCap.round;
        for (var i = 1; i < p.length; i++) {
          c.drawLine(p[i - 1], p[i], pen);
        }
      }
    }
  }

  Future<void> addText(Offset at) async {
    var value = '';
    await showDialog<void>(
        context: context,
        builder: (d) => AlertDialog(
              content: TextField(autofocus: true, onChanged: (v) => value = v),
              actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Add'))],
            ));
    if (value.isNotEmpty) setState(() => marks.add((color, value, [at])));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.text ? 'Text' : 'Draw'), actions: [
          IconButton(
              onPressed: () => setState(() { if (marks.isNotEmpty) marks.removeLast(); }),
              icon: const Icon(AppIcons.undo)),
        ]),
        body: Center(
          child: aspect == null
              ? const CircularProgressIndicator()
              : AspectRatio(
                  aspectRatio: aspect!,
                  child: LayoutBuilder(builder: (_, b) {
                    Offset at(Offset o) => Offset(o.dx / b.maxWidth, o.dy / b.maxHeight);
                    return GestureDetector(
                      onTapUp: widget.text ? (d) => addText(at(d.localPosition)) : null,
                      onPanStart: widget.text
                          ? null
                          : (d) => setState(() => marks.add((color, null, [at(d.localPosition)]))),
                      onPanUpdate: widget.text ? null : (d) => setState(() => marks.last.$3.add(at(d.localPosition))),
                      child: CustomPaint(
                          foregroundPainter: _Painter(paint),
                          child: Image.memory(widget.bytes, fit: BoxFit.fill)),
                    );
                  }),
                ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final c in colors)
                  IconButton(
                      onPressed: () => setState(() => color = c),
                      icon: Icon(c == color ? AppIcons.check_circle : AppIcons.circle, color: c, shadows: const [Shadow(blurRadius: 3)])),
              ]),
              CustomButton('Apply', () async {
                final out = await render(widget.bytes, marks: paint);
                if (context.mounted) Navigator.pop(context, out);
              }),
            ]),
          ),
        ),
      );
}

class _Painter extends CustomPainter {
  final void Function(Canvas, Size) draw;
  _Painter(this.draw);
  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);
  @override
  bool shouldRepaint(_) => true;
}
