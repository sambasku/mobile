import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/explore/presentation/widgets/sambas_map_view.dart';

void main() {
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  testWidgets('map probe', (tester) async {
    final orig = FlutterError.onError;
    FlutterError.onError = (d) {
      debugPrint('ERRTYPE=${d.exception.runtimeType}');
      debugPrint('STACK=${d.stack.toString().split('\n').take(12).join('\n')}');
      orig?.call(d);
    };
    await tester.pumpWidget(
      MaterialApp(
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Scaffold(
            body: SizedBox(
              width: 300,
              height: 300,
              child: SambasMapView(
                initialCameraPosition:
                    const CameraPosition(target: LatLng(1.2, 109.2)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
