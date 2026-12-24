import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_detail_swipe_pop.dart';
import 'package:sambasku_mobile/shared/widgets/smooth_audio_progress_bar.dart';

void main() {
  group('JinyeDetailSwipePopTracker', () {
    test('geser kanan lewat ambang = pop', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 20, dy: 0);
      t.applyDelta(dx: 40, dy: 2);
      expect(t.shouldPop(velocityDx: 0, blocked: false), isTrue);
    });

    test('flick kanan pelan jarak pendek = pop via velocity', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 24, dy: 1);
      expect(
        t.shouldPop(
          velocityDx: JinyeDetailSwipePopTracker.velocityThreshold,
          blocked: false,
        ),
        isTrue,
      );
    });

    test('geser kiri tidak pop', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: -80, dy: 0);
      expect(t.shouldPop(velocityDx: -400, blocked: false), isFalse);
    });

    test('axis vertikal tidak pop', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 4, dy: 30);
      t.applyDelta(dx: 60, dy: 10);
      expect(t.shouldPop(velocityDx: 500, blocked: false), isFalse);
    });

    test('blocked tidak pop', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 80, dy: 0);
      expect(t.shouldPop(velocityDx: 500, blocked: true), isFalse);
    });

    test('di bawah slop tidak pop', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 8, dy: 1);
      expect(t.shouldPop(velocityDx: 800, blocked: false), isFalse);
    });

    test('reset mengulang lock', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 4, dy: 30);
      t.reset();
      t.applyDelta(dx: 80, dy: 0);
      expect(t.shouldPop(velocityDx: 0, blocked: false), isTrue);
    });

    test('delta nol diabaikan', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 0, dy: 0);
      expect(t.dx, 0);
      expect(t.shouldPop(velocityDx: 800, blocked: false), isFalse);
    });

    test('kanan pendek tanpa velocity tidak pop', () {
      final t = JinyeDetailSwipePopTracker();
      t.applyDelta(dx: 24, dy: 0);
      expect(t.shouldPop(velocityDx: 50, blocked: false), isFalse);
    });
  });

  testWidgets('swipe kanan memanggil onPop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: const Scaffold(body: Center(child: Text('isi'))),
        ),
      ),
    );
    await tester.fling(find.text('isi'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(pops, 1);
  });

  testWidgets('swipe kiri tidak memanggil onPop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: const Scaffold(body: Center(child: Text('isi'))),
        ),
      ),
    );
    await tester.fling(find.text('isi'), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(pops, 0);
  });

  testWidgets('drag vertikal tidak memanggil onPop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: const Scaffold(body: Center(child: Text('isi'))),
        ),
      ),
    );
    await tester.drag(find.text('isi'), const Offset(8, 240));
    await tester.pumpAndSettle();
    expect(pops, 0);
  });

  testWidgets('route bukan current: swipe kanan tidak pop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => JinyeDetailSwipePop(
            onPop: () => pops++,
            child: Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (_) => const SizedBox(
                        height: 200,
                        child: Center(child: Text('sheet')),
                      ),
                    );
                  },
                  child: const Text('buka'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.text('sheet'), findsOneWidget);
    await tester.fling(find.text('sheet'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(pops, 0);
    expect(find.text('sheet'), findsOneWidget);
  });

  testWidgets('geser bar audio tidak pop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                child: SmoothAudioProgressBar(
                  position: Duration.zero,
                  duration: const Duration(seconds: 12),
                  isPlaying: false,
                  color: Colors.blue,
                  trackColor: Colors.grey,
                  enabled: true,
                  onSeek: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.byType(SmoothAudioProgressBar), const Offset(80, 0));
    await tester.pump();
    expect(pops, 0);
  });

  testWidgets('foto row masih bisa mundur: swipe kanan tidak pop', (
    tester,
  ) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: Scaffold(
            body: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 8,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => SizedBox(
                width: 120,
                child: ColoredBox(
                  color: Colors.primaries[i % Colors.primaries.length],
                  child: Text('foto$i'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.text('foto0'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    await tester.drag(find.text('foto2'), const Offset(180, 0));
    await tester.pumpAndSettle();
    expect(pops, 0);
  });

  testWidgets('foto row di ujung kiri: swipe kanan pop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: Scaffold(
            body: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 8,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => SizedBox(
                width: 120,
                child: ColoredBox(
                  color: Colors.primaries[i % Colors.primaries.length],
                  child: Text('foto$i'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.fling(find.text('foto0'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(pops, 1);
  });

  testWidgets('enabled false: swipe kanan tidak pop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          enabled: false,
          onPop: () => pops++,
          child: const Scaffold(body: Center(child: Text('isi'))),
        ),
      ),
    );
    await tester.fling(find.text('isi'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(pops, 0);
  });

  testWidgets('dua pointer: swipe kanan tidak pop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: const Scaffold(body: Center(child: Text('isi'))),
        ),
      ),
    );
    final center = tester.getCenter(find.text('isi'));
    final first = await tester.startGesture(center);
    final second = await tester.startGesture(center + const Offset(12, 0));
    await first.moveBy(const Offset(200, 0));
    await first.up();
    await second.up();
    await tester.pump();
    expect(pops, 0);
  });

  testWidgets('pointer cancel: swipe kanan tidak pop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: const Scaffold(body: Center(child: Text('isi'))),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('isi')),
    );
    await gesture.moveBy(const Offset(200, 0));
    await gesture.cancel();
    await tester.pump();
    expect(pops, 0);
  });

  testWidgets('enabled dimatikan saat rebuild', (tester) async {
    var pops = 0;
    Widget wrap({required bool enabled}) => MaterialApp(
      home: JinyeDetailSwipePop(
        enabled: enabled,
        onPop: () => pops++,
        child: const Scaffold(body: Center(child: Text('isi'))),
      ),
    );
    await tester.pumpWidget(wrap(enabled: true));
    await tester.pumpWidget(wrap(enabled: false));
    await tester.fling(find.text('isi'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(pops, 0);
  });

  testWidgets('tanpa ModalRoute: swipe kanan tetap pop', (tester) async {
    var pops = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: JinyeDetailSwipePop(
          onPop: () => pops++,
          child: const Center(child: Text('isi')),
        ),
      ),
    );
    await tester.fling(find.text('isi'), const Offset(300, 0), 1000);
    await tester.pump();
    expect(pops, 1);
  });
}
