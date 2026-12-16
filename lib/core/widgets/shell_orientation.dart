import 'package:flutter/widgets.dart';

/// Landscape = shell pakai sidebar kiri (logo + action global di sana),
/// header halaman tidak mengulang wordmark / lonceng (#373).
bool isLandscapeOf(BuildContext context) =>
    MediaQuery.orientationOf(context) == Orientation.landscape;
