import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import '../components/common.dart';
import '../models/photo.dart';
import 'editor_page.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});
  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  static const pageSize = 60;
  List<AssetPathEntity> albums = [];
  AssetPathEntity? current;
  final assets = <AssetEntity>[];
  final selected = <AssetEntity>[];
  final thumbs = <String, Future<Uint8List?>>{};
  int page = 0;
  bool loading = true, denied = false, more = false, opening = false;

  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    final permission = await PhotoManager.requestPermissionExtend();
    if (!permission.hasAccess) {
      if (mounted) setState(() { denied = true; loading = false; });
      return;
    }
    albums = await PhotoManager.getAssetPathList(type: RequestType.image);
    if (albums.isNotEmpty) {
      await show(albums.first);
    } else if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> show(AssetPathEntity album) async {
    current = album;
    page = 0;
    assets.clear();
    await load();
  }

  Future<void> load() async {
    final album = current!;
    setState(() => loading = true);
    final next = await album.getAssetListPaged(page: page, size: pageSize);
    if (!mounted || album != current) return;
    setState(() {
      assets.addAll(next);
      page++;
      more = next.length == pageSize;
      loading = false;
    });
  }

  Future<void> openSelected() async {
    setState(() => opening = true);
    final batch = <Photo>[];
    for (final a in selected) {
      final title = await a.titleAsync;
      // Flutter can't decode HEIC, so ask the system for a converted copy.
      final heic = RegExp(r'\.hei[cf]$', caseSensitive: false).hasMatch(title);
      final data = heic
          ? await a.thumbnailDataWithSize(ThumbnailSize(a.width, a.height), quality: 100)
          : await a.originBytes;
      if (data != null) batch.add(Photo(title, data: data));
    }
    if (!mounted) return;
    setState(() => opening = false);
    if (batch.isNotEmpty) open(context, EditorPage(batch));
  }

  Future<void> browse() async {
    final files = await ImagePicker().pickMultiImage();
    final batch = [for (final f in files) Photo(f.name, data: await f.readAsBytes())];
    if (mounted && batch.isNotEmpty) open(context, EditorPage(batch));
  }

  Widget tile(AssetEntity a) {
    final n = selected.indexOf(a) + 1;
    return GestureDetector(
      onTap: () => setState(() => n > 0 ? selected.remove(a) : selected.add(a)),
      child: Stack(fit: StackFit.expand, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: FutureBuilder(
            future: thumbs[a.id] ??= a.thumbnailDataWithSize(const ThumbnailSize.square(300)),
            builder: (_, s) => s.data == null
                ? ColoredBox(color: scheme(context).surfaceContainerHighest)
                : Image.memory(s.data!, fit: BoxFit.cover),
          ),
        ),
        if (n > 0)
          DecoratedBox(
              decoration: BoxDecoration(
                  border: Border.all(color: scheme(context).primary, width: 3),
                  borderRadius: BorderRadius.circular(12))),
        Positioned(
          top: 6,
          right: 6,
          child: CircleAvatar(
            radius: 12,
            backgroundColor: n > 0 ? const Color(0xFF6C4BF1) : const Color(0xFF2C2238),
            child: Text(n > 0 ? '$n' : '', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Screen(
        'Choose photos',
        action: Chip(label: const Text('BATCH'), shape: const StadiumBorder(),
            backgroundColor: scheme(context).secondaryContainer, side: BorderSide.none),
        [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            PopupMenuButton<AssetPathEntity>(
              onSelected: show,
              itemBuilder: (_) => [for (final a in albums) PopupMenuItem(value: a, child: Text(a.name))],
              child: Chip(
                label: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: [
                  Text(current?.name ?? 'Recents'),
                  const Icon(AppIcons.chevron_down, size: 16),
                ]),
                shape: const StadiumBorder(),
                backgroundColor: scheme(context).secondaryContainer,
                side: BorderSide.none,
              ),
            ),
            Text('${selected.length} selected',
                style: TextStyle(color: scheme(context).primary, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          if (denied) ...[
            const StatusView(AppIcons.image_outlined, 'Photo access needed', 'Allow access to see your photos.'),
            CustomButton('Open settings', PhotoManager.openSetting, tonal: true),
          ] else if (!loading && assets.isEmpty)
            const StatusView(AppIcons.image_outlined, 'No photos to show',
                'Photos you add to your library will appear here.'),
          GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [for (final a in assets) tile(a)],
          ),
          if (loading) const Center(child: CircularProgressIndicator()),
          if (more && !loading) TextButton(onPressed: load, child: const Text('Load more')),
          TextButton(onPressed: browse, child: const Text('Browse files')),
        ],
        bottom: selected.isEmpty
            ? null
            : CustomButton(opening ? 'Opening…' : 'Continue with ${selected.length} photos',
                () { if (!opening) openSelected(); }),
      );
}
