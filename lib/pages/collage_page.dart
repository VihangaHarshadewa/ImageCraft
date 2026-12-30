import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../components/common.dart';
import '../services/image_ops.dart';
import 'export_page.dart';

class CollagePage extends StatefulWidget {
  const CollagePage({super.key});
  @override
  State<CollagePage> createState() => _CollagePageState();
}

class _CollagePageState extends State<CollagePage> {
  List<Uint8List> photos = [];
  int layout = 1;
  bool busy = false;

  Future<void> pick() async {
    final files = await ImagePicker().pickMultiImage(maxWidth: 2048, maxHeight: 2048);
    final data = [for (final f in files.take(9)) await f.readAsBytes()];
    if (mounted && data.isNotEmpty) setState(() => photos = data);
  }

  Future<void> create() async {
    setState(() => busy = true);
    final columns = layout + 1;
    final rows = (photos.length / columns).ceil();
    const width = 2048.0, gap = 16.0;
    final cell = (width - gap * (columns + 1)) / columns;
    final height = rows * (cell + gap) + gap;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
    for (final (i, bytes) in photos.indexed) {
      final image = await decode(bytes);
      final side = image.width < image.height ? image.width : image.height;
      canvas.drawImageRect(
          image,
          Rect.fromCenter(
              center: Offset(image.width / 2, image.height / 2),
              width: side.toDouble(), height: side.toDouble()),
          Rect.fromLTWH(gap + (i % columns) * (cell + gap), gap + (i ~/ columns) * (cell + gap), cell, cell),
          Paint()..filterQuality = FilterQuality.high);
    }
    final result = await recorder.endRecording().toImage(width.round(), height.round());
    final data = await result.toByteData(format: ui.ImageByteFormat.png);
    result.dispose();
    if (!mounted) return;
    setState(() => busy = false);
    open(context, ExportPage(data!.buffer.asUint8List(), 'collage.png'));
  }

  @override
  Widget build(BuildContext context) => Screen('Collage', [
        Pills(const ['1 column', '2 columns', '3 columns'], layout, (i) => setState(() => layout = i)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: layout + 1,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final p in photos) Image.memory(p, fit: BoxFit.cover, cacheWidth: 600)],
        ),
        const SizedBox(height: 12),
        CustomButton('Choose up to 9 photos', pick, tonal: true),
      ],
          bottom: photos.length < 2
              ? null
              : CustomButton(busy ? 'Creating…' : 'Create collage', () { if (!busy) create(); }));
}
