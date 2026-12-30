import 'package:flutter/material.dart';
import '../components/common.dart';
import '../components/bottom_nav.dart';
import 'package:image_picker/image_picker.dart';
import '../models/photo.dart';
import '../services/storage_service.dart';
import 'editor_page.dart';
import 'gallery_page.dart';
import 'settings_page.dart';
import 'batch_page.dart';
import 'collage_page.dart';
import 'pdf_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  bool galleryOpened = false;

  void select(int i) => setState(() {
        tab = i;
        if (i == 1) galleryOpened = true;
      });
  String query = '';

  /// Opens a tool on a photo chosen from the phone.
  Future<void> launch(String? tool) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final photo = Photo(file.name, data: await file.readAsBytes());
    if (mounted) open(context, EditorPage([photo], start: tool));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: tab, children: [SafeArea(child: _home(context)), galleryOpened ? const GalleryPage() : const SizedBox(), SettingsPage(onHome: () => setState(() => tab = 0))]),
        bottomNavigationBar: BottomNav(tab, select),
      );

  Widget _home(BuildContext context) {
    final s = scheme(context);
    final tools = <(IconData, String, String, VoidCallback)>[
      (AppIcons.edit_outlined, 'Edit', 'Crop, draw, text', () => launch(null)),
      (AppIcons.swap_horiz, 'Convert', 'JPG, PNG, WebP', () => launch('Save')),
      (AppIcons.auto_awesome_outlined, 'AI', 'Enhance, clean up', () => soon(context)),
      (AppIcons.description_outlined, 'PDF', 'Images to PDF', () => open(context, const PdfPage())),
      (AppIcons.image_outlined, 'Batch', 'Resize, watermark', () => open(context, const BatchPage())),
      (AppIcons.crop_original, 'Collage', '2 to 9 photos', () => open(context, const CollagePage())),
      (AppIcons.tune, 'Utilities', 'Resize, compress', () => launch('Resize')),
    ].where((t) => '${t.$2} ${t.$3}'.toLowerCase().contains(query));

    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(spacing: 10, children: [
        Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: s.primary, borderRadius: BorderRadius.circular(12)),
            child: Icon(AppIcons.crop_original, color: s.onPrimary)),
        const Expanded(child: Text('ImageCraft', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
        IconButton(onPressed: () => setState(() => tab = 2), icon: const Icon(AppIcons.settings_outlined)),
      ]),
      const SizedBox(height: 16),
      TextField(
        onChanged: (v) => setState(() => query = v.toLowerCase()),
        decoration: InputDecoration(
          hintText: 'Search tools',
          prefixIcon: const Icon(AppIcons.search),
          filled: true,
          fillColor: s.surfaceContainer,
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: s.outlineVariant)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: s.primary)),
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFF2C1A4D), borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('YOUR CREATIVE TOOLBOX',
                  style: TextStyle(color: Color(0xFFFFC0AB), fontSize: 10, fontWeight: FontWeight.w700)),
              Text('Make it yours.',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              Text('Open an image to get started', style: TextStyle(color: Color(0xFFD6C5FF), fontSize: 12)),
            ]),
          ),
          IconButton.filled(
            onPressed: () => select(1),
            style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A59),
                foregroundColor: const Color(0xFF2C1A4D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            icon: const Icon(AppIcons.arrow_forward),
          ),
        ]),
      ),
      const Heading('Favorite tools'),
      Row(spacing: 8, children: [
        for (final (icon, label, page) in [
          (AppIcons.crop, 'Crop', 'Crop'),
          (AppIcons.open_in_full, 'Resize', 'Resize'),
          (AppIcons.filter_vintage_outlined, 'Filters', 'Filters'),
        ])
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: () => launch(page),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), padding: EdgeInsets.zero),
              icon: Icon(icon, size: 18),
              label: Text(label),
            ),
          ),
      ]),
      const Heading('Recent files'),
      ValueListenableBuilder(
        valueListenable: recents,
        builder: (_, list, __) => Column(children: [
          if (list.isEmpty) const Text('Photos you open will appear here.'),
          for (final p in list)
            Tile(Picture(p, size: 44), p.name, 'Tap to edit', onTap: () => open(context, EditorPage([p]))),
        ]),
      ),
      const Heading('All tools'),
      LayoutBuilder(
        builder: (_, box) => Wrap(spacing: 8, runSpacing: 4, children: [
          for (final t in tools)
            SizedBox(
              width: (box.maxWidth - 8) / 2,
              child: Tile(Icon(t.$1, color: s.primary), t.$2, t.$3, onTap: t.$4),
            ),
        ]),
      ),
    ]);
  }
}
