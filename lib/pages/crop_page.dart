import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../components/common.dart';
import '../services/image_ops.dart';

class CropPage extends StatefulWidget {
  final Uint8List bytes;
  const CropPage(this.bytes, {super.key});
  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage> {
  static const pad = 24.0;
  late Uint8List bytes = widget.bytes;
  double? aspect;
  int ratio = 0;
  Rect crop = const Rect.fromLTWH(0, 0, 1, 1);

  @override
  void initState() {
    super.initState();
    measure();
  }

  Future<void> measure() async {
    final image = await decode(bytes);
    if (!mounted) return;
    aspect = image.width / image.height;
    image.dispose();
    select(ratio);
  }

  /// Width / height of the crop box in image fractions, or null when free.
  double? get lock => ratio == 0 ? null : [1.0, 4 / 3, 16 / 9][ratio - 1] / aspect!;

  void select(int i) {
    if (aspect == null) return;
    setState(() {
      ratio = i;
      final k = lock;
      final w = k == null ? 1.0 : math.min(1.0, k);
      final h = k == null ? 1.0 : math.min(1.0, 1 / k);
      crop = Rect.fromLTWH((1 - w) / 2, (1 - h) / 2, w, h);
    });
  }

  void move(Offset d) => setState(() {
        crop = crop.shift(Offset(d.dx.clamp(-crop.left, 1 - crop.right),
            d.dy.clamp(-crop.top, 1 - crop.bottom)));
      });

  /// Drags one corner while the opposite corner stays fixed.
  void resize(bool left, bool top, Offset d) => setState(() {
        final fixedX = left ? crop.right : crop.left;
        final fixedY = top ? crop.bottom : crop.top;
        final roomX = left ? fixedX : 1 - fixedX;
        final roomY = top ? fixedY : 1 - fixedY;
        var w = (crop.width + (left ? -d.dx : d.dx)).clamp(math.min(.1, roomX), roomX).toDouble();
        var h = (crop.height + (top ? -d.dy : d.dy)).clamp(math.min(.1, roomY), roomY).toDouble();
        final k = lock;
        if (k != null) {
          w = math.min(w, roomY * k);
          h = w / k;
        }
        crop = Rect.fromLTWH(left ? fixedX - w : fixedX, top ? fixedY - h : fixedY, w, h);
      });

  Future<void> turn(bool flip) async {
    bytes = await render(bytes, turns: flip ? 0 : 3, flip: flip);
    await measure();
  }

  Widget editor() => LayoutBuilder(builder: (_, box) {
        final maxW = box.maxWidth - pad * 2, maxH = box.maxHeight - pad * 2;
        final w = math.min(maxW, maxH * aspect!);
        final h = w / aspect!;
        final area = Rect.fromLTWH(
            pad + crop.left * w, pad + crop.top * h, crop.width * w, crop.height * h);
        Offset fraction(Offset d) => Offset(d.dx / w, d.dy / h);
        return Center(
          child: SizedBox(
            width: w + pad * 2,
            height: h + pad * 2,
            child: Stack(children: [
              Positioned(
                  left: pad, top: pad, width: w, height: h,
                  child: Image.memory(bytes, fit: BoxFit.fill, gaplessPlayback: true)),
              Positioned.fill(child: CustomPaint(painter: _CropPainter(area, Size(w, h)))),
              Positioned.fromRect(
                rect: area,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) => move(fraction(d.delta)),
                ),
              ),
              for (final left in [true, false])
                for (final top in [true, false])
                  Positioned.fromRect(
                    rect: Rect.fromCircle(
                        center: Offset(left ? area.left : area.right, top ? area.top : area.bottom),
                        radius: pad),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanUpdate: (d) => resize(left, top, fraction(d.delta)),
                    ),
                  ),
            ]),
          ),
        );
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Crop')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(spacing: 12, children: [
              Expanded(
                  child: aspect == null
                      ? const Center(child: CircularProgressIndicator())
                      : editor()),
              Pills(const ['Free', '1:1', '4:3', '16:9'], ratio, select),
              Pills(const ['Rotate', 'Flip'], -1, (i) => turn(i == 1)),
              CustomButton('Apply crop', () async {
                final out = await render(bytes, area: crop);
                if (context.mounted) Navigator.pop(context, out);
              }),
            ]),
          ),
        ),
      );
}

class _CropPainter extends CustomPainter {
  final Rect area;
  final Size image;
  _CropPainter(this.area, this.image);

  @override
  void paint(Canvas canvas, Size size) {
    const blue = Color(0xFF2196F3);
    final photo = const Offset(_CropPageState.pad, _CropPageState.pad) & image;
    canvas.drawPath(
        Path.combine(PathOperation.difference, Path()..addRect(photo), Path()..addRect(area)),
        Paint()..color = Colors.black54);
    final line = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = area.left + area.width * i / 3, y = area.top + area.height * i / 3;
      canvas.drawLine(Offset(x, area.top), Offset(x, area.bottom), line);
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), line);
    }
    canvas.drawRect(
        area,
        Paint()
          ..color = blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    for (final p in [area.topLeft, area.topRight, area.bottomLeft, area.bottomRight]) {
      canvas.drawCircle(p, 10, Paint()..color = Colors.white);
      canvas.drawCircle(p, 8, Paint()..color = blue);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) => old.area != area || old.image != image;
}
