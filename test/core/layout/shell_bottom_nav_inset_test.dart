import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/layout/shell_bottom_nav_inset.dart';

void main() {
  testWidgets('inset = 2/3 padding bawah, sama FBottomNavigationBar Home', (
    tester,
  ) async {
    late double inset;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(bottom: 34)),
        child: Builder(
          builder: (context) {
            inset = shellBottomNavBarInset(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(inset, closeTo(34 * 2 / 3, 0.001));
  });

  testWidgets('keyboard terbuka: padding bawah 0, inset 0', (tester) async {
    late double inset;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          padding: EdgeInsets.zero,
          viewPadding: EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.only(bottom: 300),
        ),
        child: Builder(
          builder: (context) {
            inset = shellBottomNavBarInset(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(inset, 0);
  });
}
