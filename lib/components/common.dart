import 'package:flutter/material.dart';
export '../theme/app_icons.dart';
export 'app_button.dart';
export 'section_heading.dart';
export 'option_pills.dart';
export 'info_tile.dart';
export 'photo_view.dart';
export 'screen_layout.dart';
export 'panel.dart';
export 'slider_labels.dart';
export 'status_view.dart';

ColorScheme scheme(BuildContext c) => Theme.of(c).colorScheme;
void open(BuildContext c, Widget page) => Navigator.push(c, MaterialPageRoute(builder: (_) => page));
void soon(BuildContext c) =>
    ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Coming soon')));
