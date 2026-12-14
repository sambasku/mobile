import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sambasku_mobile/features/share/data/share_video_composer.dart';

class _FakePathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => '/tmp/sambasku-test';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(ShareVideoComposer.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> calls;

  setUp(() {
    calls = <MethodCall>[];
    PathProviderPlatform.instance = _FakePathProvider();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'compose':
          final args = Map<String, dynamic>.from(call.arguments as Map);
          return args['outputPath'] as String;
        case 'saveToGallery':
          return null;
        default:
          fail('method tak dikenal: ${call.method}');
      }
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('saveToGalleryArgs hanya kirim path (kontrak #471)', () {
    expect(
      ShareVideoComposer.saveToGalleryArgs('/tmp/out.mp4'),
      {'path': '/tmp/out.mp4'},
    );
  });

  test('saveToGallery invoke MethodChannel saveToGallery + path', () async {
    await ShareVideoComposer.saveToGallery('/tmp/sambasku-share-1.mp4');

    expect(calls, hasLength(1));
    expect(calls.single.method, 'saveToGallery');
    expect(calls.single.arguments, {'path': '/tmp/sambasku-share-1.mp4'});
  });

  test('saveToGallery propagasi PlatformException dari native', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'save', message: 'MediaStore insert gagal');
    });

    await expectLater(
      ShareVideoComposer.saveToGallery('/tmp/x.mp4'),
      throwsA(
        isA<PlatformException>()
            .having((e) => e.code, 'code', 'save')
            .having((e) => e.message, 'message', 'MediaStore insert gagal'),
      ),
    );
  });

  test('compose kirim argumen lengkap dan kembalikan outputPath', () async {
    final out = await ShareVideoComposer.compose(
      videoPath: '/tmp/src.mp4',
      overlayPngPath: '/tmp/overlay.png',
      maxSeconds: 12,
    );

    expect(calls, hasLength(1));
    expect(calls.single.method, 'compose');
    final args = Map<String, dynamic>.from(calls.single.arguments as Map);
    expect(args['videoPath'], '/tmp/src.mp4');
    expect(args['overlayPngPath'], '/tmp/overlay.png');
    expect(args['maxSeconds'], 12);
    expect(args['outputPath'], isA<String>());
    expect(args['outputPath'] as String, contains('sambasku-share-'));
    expect(args['outputPath'] as String, endsWith('.mp4'));
    expect(out, args['outputPath']);
  });

  test('compose gagal jika native return kosong', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => '');

    await expectLater(
      ShareVideoComposer.compose(
        videoPath: '/tmp/src.mp4',
        overlayPngPath: '/tmp/overlay.png',
      ),
      throwsA(isA<StateError>()),
    );
  });
}
