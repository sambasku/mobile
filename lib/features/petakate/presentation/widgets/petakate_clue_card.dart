import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Kartu petunjuk arti/padanan di layar main Petakate.
class PetakateClueCard extends StatelessWidget {
  const PetakateClueCard({
    super.key,
    required this.label,
    required this.clue,
  });

  final String label;
  final String clue;

  @override
  Widget build(BuildContext context) {
    return FTileGroup(
      children: [
        FTile(
          title: Text(label),
          subtitle: Text(clue),
        ),
      ],
    );
  }
}
