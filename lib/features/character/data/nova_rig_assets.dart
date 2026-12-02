import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

final class NovaRigAssets {
  NovaRigAssets(this.helmet, this.atlas, this.parts);
  final ui.Image helmet, atlas;
  final Map<String, ui.Rect> parts;
  static Future<NovaRigAssets>? _cached;
  static NovaRigAssets? get loaded => _loaded;
  static NovaRigAssets? _loaded;

  /// These two immutable textures are shared for the application lifetime.
  static Future<NovaRigAssets> load() =>
      _cached ??= _load().catchError((Object error, StackTrace stack) {
        _cached = null;
        Error.throwWithStackTrace(error, stack);
      });
  static Future<ui.Image> _image(String name) async {
    final bytes = await rootBundle.load('assets/character/runtime-v1/$name');
    final codec = await ui.instantiateImageCodec(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  static Future<NovaRigAssets> _load() async {
    final parts = jsonDecode(
      await rootBundle.loadString('assets/character/runtime-v1/rig.json'),
    ) as Map<String, dynamic>;
    final rects = (parts['parts'] as Map<String, dynamic>).map((key, value) {
      final a = (value as List).cast<num>();
      return MapEntry(
        key,
        ui.Rect.fromLTWH(
          a[0].toDouble(),
          a[1].toDouble(),
          a[2].toDouble(),
          a[3].toDouble(),
        ),
      );
    });
    final images = await Future.wait([
      _image('helmet.png'),
      _image('body-atlas.png'),
    ]);
    return _loaded = NovaRigAssets(images[0], images[1], rects);
  }
}
