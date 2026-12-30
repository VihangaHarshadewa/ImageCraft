import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../components/common.dart';
import '../models/photo.dart';
import '../services/storage_service.dart';
import 'crop_page.dart';
import 'filters_page.dart';
import 'annotate_page.dart';
import 'export_page.dart';

class EditorPage extends StatefulWidget {
  final List<Photo> batch;
  final String? start;
  const EditorPage(this.batch, {super.key, this.start});
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  int index = 0, step = 0;
  List<Uint8List> history = [];
  final edits = <int, (List<Uint8List>, int)>{};

  @override
  void initState() {
    super.initState();
    load().then((_) { if (mounted && widget.start != null) use(widget.start!); });
  }

  Future<void> load() async {
    final at = index;
    var saved = edits[at];
    if (saved == null) {
      final b = await widget.batch[at].load();
      await remember(widget.batch[at].name, b);
      final key = '${widget.batch[at].name}_${b.length}';
      keys[at] = key;
      final draft = await readDraft(key);
      saved = draft == null ? ([b], 0) : ([b, draft], 1);
    }
    if (mounted && at == index) setState(() { history = saved!.$1; step = saved.$2; });
  }

  final keys = <int, String>{};

  /// Moves through history and keeps the draft in step.
  void change(VoidCallback update) {
    setState(update);
    writeDraft(keys[index]!, step == 0 ? null : history[step]);
  }

  String get name => widget.batch[index].name;

  Future<void> use(String tool) async {
    final b = history[step];
    if (tool == 'Resize' || tool == 'Save') {
      final key = keys[index]!;
      final before = saveCount;
      await Navigator.push(context,
          MaterialPageRoute(builder: (_) => ExportPage(b, name, resize: tool == 'Resize')));
      if (saveCount > before) writeDraft(key, null);
      return;
    }
    final page = switch (tool) {
      'Crop' => CropPage(b),
      'Filters' => FiltersPage(b),
      _ => AnnotatePage(b, text: tool == 'Text'),
    };
    final out = await Navigator.push<Uint8List>(context, MaterialPageRoute(builder: (_) => page));
    if (out != null) {
      change(() { history = [...history.take(step + 1), out]; step++; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = history.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Editor'), actions: [
        IconButton(onPressed: step > 0 ? () => change(() => step--) : null, icon: const Icon(AppIcons.undo)),
        IconButton(
            onPressed: step < history.length - 1 ? () => change(() => step++) : null,
            icon: const Icon(AppIcons.redo)),
        FilledButton.tonal(onPressed: ready ? () => use('Save') : null, child: const Text('Save')),
        const SizedBox(width: 12),
      ]),
      body: Column(children: [
        ListTile(
          title: Text(name),
          trailing: TextButton(
              onPressed: () {
                if (history.isEmpty) return;
                edits[index] = (history, step);
                setState(() { index = (index + 1) % widget.batch.length; history = []; step = 0; });
                load();
              },
              child: Text('${index + 1} of ${widget.batch.length}')),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: scheme(context).surfaceContainerHighest, borderRadius: BorderRadius.circular(20)),
            child: ready ? Image.memory(history[step], gaplessPlayback: true) : const CircularProgressIndicator(),
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          for (final (icon, label) in const [
            (AppIcons.crop, 'Crop'), (AppIcons.open_in_full, 'Resize'), (AppIcons.filter_vintage_outlined, 'Filters'),
            (AppIcons.edit_outlined, 'Draw'), (AppIcons.title, 'Text')])
            TextButton(
                onPressed: ready ? () => use(label) : null,
                child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon), Text(label)])),
        ]),
      ),
    );
  }
}
