import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import '../components/common.dart';
import '../services/image_ops.dart';
import '../services/storage_service.dart';

/// Resize, convert, compress and watermark many photos. Output has no EXIF data.
class BatchPage extends StatefulWidget {
  const BatchPage({super.key});
  @override
  State<BatchPage> createState() => _BatchPageState();
}

class _BatchPageState extends State<BatchPage> {
  static const types = [CompressFormat.jpeg, CompressFormat.png, CompressFormat.webp];
  static const scales = [1.0, .75, .5, .25];
  static const limits = [0, 200, 500, 1024]; // KB, 0 = no limit
  List<XFile> files = [];
  int format = 0, scale = 0, limit = 0, done = 0;
  String watermark = '', status = '';
  bool busy = false;

  Future<void> pick() async {
    final picked = await ImagePicker().pickMultiImage();
    if (mounted && picked.isNotEmpty) setState(() { files = picked; status = ''; });
  }

  void stamp(Canvas canvas, Size size) {
    final text = TextPainter(
        text: TextSpan(
            text: watermark,
            style: TextStyle(color: Colors.white70, fontSize: size.width / 22,
                shadows: const [Shadow(blurRadius: 4)])),
        textDirection: TextDirection.ltr)
      ..layout(maxWidth: size.width * .9);
    final gap = size.width * .03;
    text.paint(canvas, Offset(size.width - text.width - gap, size.height - text.height - gap));
  }

  /// Returns the converted image and whether it met the size limit.
  Future<(Uint8List, bool)> convert(Uint8List source) async {
    final png = await render(source, marks: watermark.isEmpty ? null : stamp);
    final image = await decode(png);
    var width = image.width * scales[scale], height = image.height * scales[scale];
    image.dispose();
    final max = limits[limit] * 1024;
    var quality = 90;
    while (true) {
      final out = await FlutterImageCompress.compressWithList(png,
          minWidth: width.round(), minHeight: height.round(), quality: quality, format: types[format]);
      if (max == 0 || out.length <= max) return (out, true);
      if (format != 1 && quality > 45) {
        quality -= 15; // PNG ignores quality, so it can only shrink
      } else if (width > 320) {
        width *= .8;
        height *= .8;
      } else {
        return (out, false);
      }
    }
  }

  Future<void> run() async {
    setState(() { busy = true; done = 0; status = ''; });
    var failed = 0, over = 0;
    try {
      if (!await Gal.hasPermission(toAlbum: true)) await Gal.requestPermission(toAlbum: true);
      final stamp = DateTime.now().millisecondsSinceEpoch;
      for (final (i, file) in files.indexed) {
        if (!mounted) return;
        try {
          final (out, fits) = await convert(await file.readAsBytes());
          await Gal.putImageBytes(out, album: album.value, name: 'ImageCraft_${stamp}_$i');
          if (!fits) over++;
        } catch (e) {
          debugPrint('Batch failed: $e');
          failed++;
        }
        if (mounted) setState(() => done = i + 1);
      }
      status = 'Saved ${files.length - failed} of ${files.length}.'
          '${over > 0 ? ' $over still above the size limit.' : ''}';
    } catch (e) {
      status = 'Couldn’t save: $e';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Screen('Batch tools', [
        CustomButton(files.isEmpty ? 'Choose photos' : '${files.length} photos chosen',
            () { if (!busy) pick(); }, tonal: true),
        const Heading('Format'),
        Pills(const ['JPG', 'PNG', 'WebP'], format, (i) => setState(() => format = i)),
        const Heading('Resize'),
        Pills(const ['100%', '75%', '50%', '25%'], scale, (i) => setState(() => scale = i)),
        const Heading('Target size'),
        Pills(const ['Any', '200 KB', '500 KB', '1 MB'], limit, (i) => setState(() => limit = i)),
        const Heading('Watermark'),
        TextField(
            onChanged: (v) => watermark = v.trim(),
            decoration: const InputDecoration(hintText: 'Optional text', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        const Text('Saved copies have EXIF data, including location, removed.'),
        if (busy) LinearProgressIndicator(value: done / files.length),
        Text(status),
      ],
          bottom: files.isEmpty
              ? null
              : CustomButton(busy ? 'Saving $done of ${files.length}…' : 'Process and save',
                  () { if (!busy) run(); }));
}
