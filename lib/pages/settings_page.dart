import 'package:flutter/material.dart';
import '../components/common.dart';
import '../services/storage_service.dart';

class SettingsPage extends StatelessWidget {
  final VoidCallback onHome;
  const SettingsPage({super.key, required this.onHome});
  Future<void> rename(BuildContext context) async {
    var value = album.value;
    await showDialog<void>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('Album name'),
              content: TextFormField(initialValue: value, onChanged: (v) => value = v),
              actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Save'))],
            ));
    final clean = value.replaceAll(RegExp(r'[\\/:]'), '').trim();
    if (clean.isNotEmpty) album.value = clean;
  }

  Future<void> confirmClear(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Clear recent files?'),
        content: const Text('Photos in your gallery are not deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Clear')),
        ],
      ),
    );
    if (yes == true) await clearRecents();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: themeMode,
        builder: (context, mode, _) => Screen('Settings', [
          const Heading('Preferences'),
          const Text('Make ImageCraft work the way you do.'),
          const SizedBox(height: 12),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
              const Text('Appearance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Pills(const ['System', 'Light', 'Dark'], mode.index, (i) => themeMode.value = ThemeMode.values[i]),
            ]),
          ),
          Panel(
            child: Column(children: [
              const ListTile(leading: Icon(AppIcons.language), title: Text('Language'), subtitle: Text('English')),
              ValueListenableBuilder(
                valueListenable: album,
                builder: (_, name, __) => ListTile(
                    leading: const Icon(AppIcons.folder_outlined),
                    title: const Text('Default save folder'),
                    subtitle: Text('$name album'),
                    onTap: () => rename(context)),
              ),
              ListTile(
                  leading: const Icon(AppIcons.info_outline),
                  title: const Text('About ImageCraft'),
                  subtitle: const Text('Version 1.0.0'),
                  onTap: () => showAboutDialog(context: context, applicationName: 'ImageCraft', applicationVersion: '1.0.0')),
            ]),
          ),
          Panel(
            child: ValueListenableBuilder(
              valueListenable: recents,
              builder: (context, list, __) => ListTile(
                leading: const Icon(AppIcons.trash),
                title: const Text('Clear recent files'),
                subtitle: Text(list.isEmpty ? 'No recent files' : '${list.length} saved in the app'),
                enabled: list.isNotEmpty,
                onTap: () => confirmClear(context),
              ),
            ),
          ),
          const Panel(child: Text('🔒  Your edited files stay on this device.')),
          CustomButton('Back to home', onHome, tonal: true),
        ]),
      );
}
