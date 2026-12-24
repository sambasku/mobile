import 'package:flutter/widgets.dart';

/// Rebuild [builder] hanya saat hasil [selector] berubah, bukan tiap notify
/// [listenable].
///
/// Dipakai untuk subtree yang membaca controller teks tapi tidak butuh rebuild
/// per ketikan (mis. tombol kirim yang hanya peduli boleh kirim atau tidak).
/// [selector] dievaluasi ulang tiap notify dan tiap widget di-update parent,
/// jadi boleh membaca nilai dari scope build luar. Hasilnya dibandingkan pakai
/// `==` (record Dart sudah punya kesetaraan struktural).
class ListenableSelectorBuilder<T> extends StatefulWidget {
  const ListenableSelectorBuilder({
    super.key,
    required this.listenable,
    required this.selector,
    required this.builder,
  });

  final Listenable listenable;
  final T Function() selector;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<ListenableSelectorBuilder<T>> createState() =>
      _ListenableSelectorBuilderState<T>();
}

class _ListenableSelectorBuilderState<T>
    extends State<ListenableSelectorBuilder<T>> {
  late T _value;

  @override
  void initState() {
    super.initState();
    _value = widget.selector();
    widget.listenable.addListener(_onNotify);
  }

  @override
  void didUpdateWidget(covariant ListenableSelectorBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable.removeListener(_onNotify);
      widget.listenable.addListener(_onNotify);
    }
    _value = widget.selector();
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_onNotify);
    super.dispose();
  }

  void _onNotify() {
    final next = widget.selector();
    if (next == _value) return;
    setState(() => _value = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}
