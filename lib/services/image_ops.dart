import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

Future<ui.Image> decode(Uint8List b) => decodeImageFromList(b);

/// Redraws an image with crop (fractions), rotation, flip, filter or marks. Returns PNG.
Future<Uint8List> render(Uint8List bytes,
    {Rect area = const Rect.fromLTWH(0, 0, 1, 1), int turns = 0, bool flip = false,
    ColorFilter? filter, void Function(Canvas, Size)? marks}) async {
  final img = await decode(bytes);
  final src = Rect.fromLTWH(area.left * img.width, area.top * img.height,
      area.width * img.width, area.height * img.height);
  final size = src.size;
  final out = turns.isOdd ? size.flipped : size;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.translate(out.width / 2, out.height / 2);
  c.rotate(turns * 1.5707963267948966);
  if (flip) c.scale(-1, 1);
  c.translate(-size.width / 2, -size.height / 2);
  c.drawImageRect(img, src, Offset.zero & size, Paint()..colorFilter = filter);
  marks?.call(c, size);
  final result = await rec.endRecording().toImage(out.width.round(), out.height.round());
  final data = await result.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  result.dispose();
  return data!.buffer.asUint8List();
}
