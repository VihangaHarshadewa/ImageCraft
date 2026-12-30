import 'package:flutter/material.dart';
import '../models/photo.dart';
import 'common.dart';

class Picture extends StatelessWidget {
  final Photo photo;
  final double? size;
  final int? cache;
  const Picture(this.photo, {super.key, this.size, this.cache = 400});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image(image: ResizeImage.resizeIfNeeded(cache, null, photo.image), width: size, height: size, fit: BoxFit.cover),
      );
}
