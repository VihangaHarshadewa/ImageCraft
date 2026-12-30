import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import '../components/common.dart';
import '../services/storage_service.dart';

class SavingPage extends StatefulWidget {
  final Future<Uint8List> Function() encode;
  final String name;
  const SavingPage(this.encode, this.name, {super.key});
  @override
  State<SavingPage> createState() => _SavingPageState();
}

class _SavingPageState extends State<SavingPage> {
  bool? ok;

  @override
  void initState() {
    super.initState();
    save();
  }

  Future<void> save() async {
    setState(() => ok = null);
    var result = false;
    try {
      final bytes = await widget.encode();
      if (!mounted) return; // cancelled
      if (!await Gal.hasPermission(toAlbum: true)) await Gal.requestPermission(toAlbum: true);
      await Gal.putImageBytes(bytes, album: album.value, name: widget.name.split('.').first);
      await remember(widget.name, bytes);
      saveCount++;
      result = true;
    } catch (e) {
      debugPrint('Save failed: $e');
    }
    if (mounted) setState(() => ok = result);
  }

  @override
  Widget build(BuildContext context) => Screen('Export', [
        const SizedBox(height: 120),
        StatusView(
          ok == null ? AppIcons.hourglass_top : ok! ? AppIcons.check : AppIcons.warning_amber,
          ok == null ? 'Exporting image…' : ok! ? 'Image saved' : 'Couldn’t save image',
          ok == null
              ? 'Keep ImageCraft open while your image is saved.'
              : ok!
                  ? '${widget.name} is in your ${album.value} album. Your original is unchanged.'
                  : 'Check photo access and free space, then try again.',
          extra: ok == null ? const LinearProgressIndicator() : null,
        ),
      ],
          bottom: CustomButton(ok == null ? 'Cancel' : ok! ? 'Done' : 'Try again',
              ok == false ? save : () => Navigator.pop(context), tonal: ok == null));
}
