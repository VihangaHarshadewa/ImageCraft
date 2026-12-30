import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter/painting.dart';

class Photo {
  final String name;
  final String? asset;
  final Uint8List? data;
  const Photo(this.name, {this.asset, this.data});
  ImageProvider get image => data != null ? MemoryImage(data!) : AssetImage(asset!) as ImageProvider;
  Future<Uint8List> load() async => data ?? (await rootBundle.load(asset!)).buffer.asUint8List();
}
