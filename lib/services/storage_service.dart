import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/photo.dart';

/// Saved settings and recent files.
final themeMode = ValueNotifier(ThemeMode.system);
final album = ValueNotifier('ImageCraft');
final recents = ValueNotifier(<Photo>[]);
/// Counts successful saves, so the editor knows when a draft is done with.
int saveCount = 0;
late SharedPreferences _prefs;
late Directory _dir;

Future<void> initStorage() async {
  _prefs = await SharedPreferences.getInstance();
  _dir = Directory('${(await getApplicationDocumentsDirectory()).path}/recents');
  await _dir.create(recursive: true);
  themeMode.value = ThemeMode.values[_prefs.getInt('theme') ?? 0];
  album.value = _prefs.getString('album') ?? 'ImageCraft';
  themeMode.addListener(() => _prefs.setInt('theme', themeMode.value.index));
  album.addListener(() => _prefs.setString('album', album.value));
  recents.value = [
    for (final name in _prefs.getStringList('recents') ?? <String>[])
      if (File('${_dir.path}/$name').existsSync())
        Photo(name, data: File('${_dir.path}/$name').readAsBytesSync()),
  ];
}

Future<void> remember(String name, Uint8List bytes) async {
  await File('${_dir.path}/$name').writeAsBytes(bytes);
  final list = [Photo(name, data: bytes), ...recents.value.where((p) => p.name != name)];
  for (final old in list.skip(5)) {
    final file = File('${_dir.path}/${old.name}');
    if (file.existsSync()) await file.delete();
  }
  recents.value = list.take(5).toList();
  await _prefs.setStringList('recents', [for (final p in recents.value) p.name]);
}

/// Unsaved edits, one file per photo.
File _draft(String key) => File('${_dir.parent.path}/draft_${key.replaceAll(RegExp(r'[^\w.]'), '_')}');

Future<Uint8List?> readDraft(String key) async =>
    await _draft(key).exists() ? _draft(key).readAsBytes() : null;

Future<void> _queue = Future.value();

/// Writes run in order; null removes the draft.
void writeDraft(String key, Uint8List? bytes) {
  _queue = _queue.then((_) async {
    if (bytes != null) {
      await _draft(key).writeAsBytes(bytes);
    } else if (await _draft(key).exists()) {
      await _draft(key).delete();
    }
  }).catchError((Object e) => debugPrint('Draft failed: $e'));
}

Future<void> clearRecents() async {
  for (final p in recents.value) {
    final file = File('${_dir.path}/${p.name}');
    if (await file.exists()) await file.delete();
  }
  recents.value = [];
  await _prefs.remove('recents');
}
