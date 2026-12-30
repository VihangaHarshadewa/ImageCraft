import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../components/common.dart';

class PdfPage extends StatefulWidget {
  const PdfPage({super.key});
  @override
  State<PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  final files = <XFile>[];
  int size = 0;
  bool busy = false;

  Future<void> add() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 90);
    if (mounted) setState(() => files.addAll(picked));
  }

  Future<void> create() async {
    setState(() => busy = true);
    try {
      final doc = pw.Document();
      for (final f in files) {
        final image = pw.MemoryImage(await f.readAsBytes());
        final format = size == 0
            ? PdfPageFormat.a4
            : PdfPageFormat(image.width!.toDouble(), image.height!.toDouble());
        doc.addPage(pw.Page(
            pageFormat: format,
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.Center(child: pw.Image(image))));
      }
      await SharePlus.instance.share(ShareParams(
          files: [XFile.fromData(await doc.save(), mimeType: 'application/pdf')],
          fileNameOverrides: ['ImageCraft.pdf']));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Couldn’t create PDF: $e')));
      }
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Screen('Images to PDF', [
        Pills(const ['A4', 'Fit image'], size, (i) => setState(() => size = i)),
        const Heading('Pages (hold and drag to reorder)'),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorder: (a, b) => setState(() => files.insert(b > a ? b - 1 : b, files.removeAt(a))),
          children: [
            for (final (i, f) in files.indexed)
              ListTile(
                key: ObjectKey(f),
                leading: Text('${i + 1}'),
                title: Text(f.name, maxLines: 1),
                trailing: TextButton(
                    onPressed: () => setState(() => files.removeAt(i)), child: const Text('Remove')),
              ),
          ],
        ),
        CustomButton('Add photos', add, tonal: true),
      ],
          bottom: files.isEmpty
              ? null
              : CustomButton(busy ? 'Creating…' : 'Create PDF', () { if (!busy) create(); }));
}
