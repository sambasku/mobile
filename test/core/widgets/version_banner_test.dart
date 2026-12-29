import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sambasku_mobile/core/theme/f_colors_x.dart';
import 'package:sambasku_mobile/core/widgets/version_banner.dart';
import 'package:sambasku_mobile/flavors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    F.appFlavor = Flavor.staging;
    PackageInfo.setMockInitialValues(
      appName: 'SambasKu',
      packageName: 'com.iamutaki.sambasku.staging',
      version: '1.3.7',
      buildNumber: '99',
      buildSignature: '',
    );
  });

  testWidgets('ribbon staging pakai kuning logo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: VersionBanner(child: SizedBox.expand())),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('v1.3.7'), findsOneWidget);

    final ribbon = tester.widget<Container>(
      find
          .ancestor(of: find.text('v1.3.7'), matching: find.byType(Container))
          .first,
    );
    final decoration = ribbon.decoration! as BoxDecoration;
    expect(decoration.color, brandYellow);

    final text = tester.widget<Text>(find.text('v1.3.7'));
    expect(text.style?.color, const Color(0xFF18181B));
  });

  testWidgets('production tidak tampilkan ribbon', (tester) async {
    F.appFlavor = Flavor.production;
    await tester.pumpWidget(
      const MaterialApp(home: VersionBanner(child: SizedBox.expand())),
    );
    await tester.pump();
    expect(find.text('v1.3.7'), findsNothing);
  });
}
