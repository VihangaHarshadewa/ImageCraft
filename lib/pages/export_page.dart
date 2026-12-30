import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'saving_page.dart';
import 'package:share_plus/share_plus.dart';
import '../components/common.dart';
import '../services/image_ops.dart';

class ExportPage extends StatefulWidget {
  final Uint8List bytes;
  final String name;
  final bool resize;
  const ExportPage(this.bytes, this.name, {super.key, this.resize = false});
  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  static const types = [CompressFormat.jpeg, CompressFormat.png, CompressFormat.webp];
  static const ext = ['jpg', 'png', 'webp'];
  int format = 0, w = 0, h = 0, width = 0;
  double quality = .85;
  int? size;

  @override
  void initState() {
    super.initState();
    decode(widget.bytes).then((i) {
      w = width = i.width;
      h = i.height;
      estimate();
    });
  }

  int get height => (width * h / w).round();
  String get file => '${widget.name.split('.').first}_edit.${ext[format]}';

  String _mb(int b) => '${(b / 1048576).toStringAsFixed(1)} MB';

  Future<Uint8List> encode() => FlutterImageCompress.compressWithList(widget.bytes,
      minWidth: width, minHeight: height, quality: (quality * 100).round(), format: types[format]);

  Future<void> estimate() async {
    setState(() => size = null);
    final out = await encode();
    if (mounted) setState(() => size = out.length);
  }

  Future<void> share() async {
    final out = await encode();
    await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(out, mimeType: 'image/${format == 0 ? 'jpeg' : ext[format]}')],
        fileNameOverrides: [file]));
  }

  Widget _field(String label, int value, int Function(int) toWidth) => TextFormField(
        key: ValueKey('$label$value'),
        initialValue: '$value',
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
            labelText: label, suffixText: 'px', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
        onFieldSubmitted: (text) {
          final v = int.tryParse(text);
          if (v != null && v > 0) {
            width = toWidth(v).clamp(1, w).toInt();
            estimate();
          }
        },
      );

  @override
  Widget build(BuildContext context) => Screen(widget.resize ? 'Resize & compress' : 'Export', [
        Tile(Image.memory(widget.bytes, width: 48, cacheWidth: 150), file, '$w × $h px'),
        if (widget.resize && w > 0) ...[
          const Heading('Dimensions'),
          Row(spacing: 8, children: [
            Expanded(child: _field('Width', width, (v) => v)),
            const Icon(AppIcons.lock_outline),
            Expanded(child: _field('Height', height, (v) => (v * w / h).round())),
          ]),
          const Text('Aspect ratio locked'),
        ],
        const Heading('Format'),
        Pills(const ['JPG', 'PNG', 'WebP'], format, (i) { format = i; estimate(); }),
        Heading('Quality', trailing: '${(quality * 100).round()}%'),
        Slider(value: quality, min: .1,
            onChanged: (v) => setState(() => quality = v), onChangeEnd: (_) => estimate()),
        const SliderLabels('Smaller file', 'Higher quality'),
        const SizedBox(height: 12),
        Panel(
          child: Column(spacing: 8, children: [
            SliderLabels('Original size', _mb(widget.bytes.length)),
            SliderLabels('Estimated output', size == null ? '…' : _mb(size!)),
          ]),
        ),
        const Text('Size is an estimate. Your original is kept.'),
      ],
          bottom: Row(spacing: 8, children: [
            Expanded(child: CustomButton('Save image', () => open(context, SavingPage(encode, file)))),
            Expanded(child: CustomButton('Share', share, tonal: true)),
          ]));
}

