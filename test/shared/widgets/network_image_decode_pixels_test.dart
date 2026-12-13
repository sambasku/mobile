import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/widgets/cached_network_image_with_fallback.dart';

void main() {
  test('uses finite constraints times DPR', () {
    final r = networkImageDecodePixels(
      maxWidth: 100,
      maxHeight: 50,
      screenSize: const Size(400, 800),
      devicePixelRatio: 2,
    );
    expect(r.width, 200);
    expect(r.height, 100);
  });

  test('falls back to screen when constraints unbounded', () {
    final r = networkImageDecodePixels(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      screenSize: const Size(360, 640),
      devicePixelRatio: 3,
    );
    expect(r.width, 1080);
    expect(r.height, 1920);
  });

  test('clamps each side to maxSidePixels', () {
    final r = networkImageDecodePixels(
      maxWidth: 2000,
      maxHeight: 2000,
      screenSize: const Size(400, 800),
      devicePixelRatio: 3,
      maxSidePixels: 1024,
    );
    expect(r.width, 1024);
    expect(r.height, 1024);
  });
}
