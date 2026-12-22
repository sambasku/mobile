import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sambasku_mobile/shared/utils/share_pdf.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.path);

  final String path;

  @override
  Future<String?> getTemporaryPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dev.fluttercommunity.plus/share');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final bytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0, 255]);

  late Directory temp;
  late PathProviderPlatform originalPathProvider;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('share_pdf_test');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FakePathProvider(temp.path);
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = originalPathProvider;
    temp.deleteSync(recursive: true);
  });

  Future<Object?> share(
    WidgetTester tester,
    Future<Object?> Function(Map<Object?, Object?> args) onShare,
  ) async {
    messenger.setMockMethodCallHandler(
      channel,
      (call) => onShare(call.arguments as Map<Object?, Object?>),
    );
    await tester.pumpWidget(
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(key: Key('anchor'), width: 120, height: 40),
      ),
    );
    final context = tester.element(find.byKey(const Key('anchor')));
    return tester.runAsync<Object?>(() async {
      try {
        await sharePdfBytes(
          context: context,
          bytes: bytes,
          filename: 'profil_Mak_Long.pdf',
        );
        return null;
      } catch (e) {
        return e;
      }
    });
  }

  testWidgets('nama, isi, mime, dan jangkar iPad diteruskan; temp bersih', (
    tester,
  ) async {
    Map<Object?, Object?>? args;
    Uint8List? shared;
    final error = await share(tester, (a) async {
      args = a;
      shared = File((a['paths']! as List).single as String).readAsBytesSync();
      return 'com.example.files';
    });

    expect(error, isNull);
    expect(
      p.basename((args!['paths']! as List).single as String),
      'profil_Mak_Long.pdf',
    );
    expect(args!['mimeTypes'], ['application/pdf']);
    expect(args!['originWidth'], 120);
    expect(args!['originHeight'], 40);
    expect(shared, bytes);
    expect(temp.listSync(), isEmpty);
  });

  testWidgets('batal share tidak melempar dan temp tetap bersih', (
    tester,
  ) async {
    final error = await share(tester, (_) async => '');
    expect(error, isNull);
    expect(temp.listSync(), isEmpty);
  });

  testWidgets('share gagal → error diteruskan dan temp tetap bersih', (
    tester,
  ) async {
    final error = await share(
      tester,
      (_) async => throw PlatformException(code: 'gagal'),
    );
    expect(error, isA<PlatformException>());
    expect(temp.listSync(), isEmpty);
  });
}
