import 'package:material_ui/material_ui.dart';

import 'bootstrap.dart';
import 'sample_api.dart';
import 'stories.dart';

/// Katalog layar untuk simulator atau HP. Cara pakai ada di README.md.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initStorybook();
  runApp(const _Storybook());
}

class _Storybook extends StatefulWidget {
  const _Storybook();

  @override
  State<_Storybook> createState() => _StorybookState();
}

class _StorybookState extends State<_Storybook> {
  var _dark = false;
  Widget? _story;

  Future<void> _open(Story story) async {
    final app = await buildStory(
      story,
      theme: _dark ? ThemeMode.dark : ThemeMode.light,
      api: SampleApiAdapter(),
    );
    if (mounted) setState(() => _story = app);
  }

  @override
  Widget build(BuildContext context) {
    final story = _story;
    if (story == null) return _catalog();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Positioned.fill(child: story),
          // Tidak terlihat, jadi tidak ikut ter-screenshot.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQueryData.fromView(View.of(context)).padding.top + 8,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onDoubleTap: () => setState(() => _story = null),
            ),
          ),
        ],
      ),
    );
  }

  Widget _catalog() => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: _dark ? Brightness.dark : Brightness.light),
    home: Scaffold(
      appBar: AppBar(title: const Text('Storybook SambasKu')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Tema gelap'),
            subtitle: const Text(
              'Ketuk dua kali di status bar untuk kembali ke daftar ini',
            ),
            value: _dark,
            onChanged: (value) => setState(() => _dark = value),
          ),
          for (final story in stories)
            ListTile(
              title: Text(story.title),
              subtitle: Text(story.route),
              onTap: () => _open(story),
            ),
        ],
      ),
    ),
  );
}
