import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/share/domain/share_models.dart';

void main() {
  ShareBackground photo({String? previewUrl}) {
    return ShareBackground(
      id: '1',
      url: 'https://images.unsplash.com/photo-1?w=1080',
      photographer: 'Ada',
      username: 'ada',
      attributionUrl: 'https://unsplash.com/photos/1',
      previewUrl: previewUrl,
    );
  }

  test('thumbUrl prefer previewUrl untuk foto', () {
    final item = photo(
      previewUrl: 'https://wsrv.nl/?url=images.unsplash.com%2Fphoto-1%3Fw%3D400',
    );
    expect(item.thumbUrl, item.previewUrl);
  });

  test('thumbUrl jatuh ke url bila preview kosong', () {
    expect(photo(previewUrl: null).thumbUrl, photo().url);
    expect(photo(previewUrl: '  ').thumbUrl, photo().url);
  });

  test('thumbUrl video juga prefer previewUrl', () {
    const item = ShareBackground(
      id: 'v1',
      url: 'https://cdn.pixabay.com/video.mp4',
      photographer: 'Ada',
      username: 'ada',
      attributionUrl: 'https://pixabay.com/v1',
      provider: 'pixabay',
      kind: ShareMediaKind.video,
      previewUrl: 'https://cdn.pixabay.com/thumb.jpg',
    );
    expect(item.thumbUrl, 'https://cdn.pixabay.com/thumb.jpg');
  });
}
