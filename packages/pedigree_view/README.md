# pedigree_view

Kanfas silsilah interaktif untuk Flutter: engine layout generasi, garis relasi
ortogonal, pan/zoom, dan node yang bisa diganti.

## Tujuan

- **Domain-agnostic**: input `PedigreeGraphData` (node, keluarga, anak).
- **Tanpa Riverpod / SQLite / l10n app** - hanya Flutter SDK.
- **Pluggable UI**: `PedigreeNodeBuilder`, `PedigreeViewTheme`, `PedigreeAvatarBuilder`.

## Contoh

```dart
final layout = PedigreeLayoutEngine.build(
  graph: graph,
  focalPersonId: 'me',
);

PedigreeInteractiveCanvas(
  graph: graph,
  focalPersonId: 'me',
  theme: PedigreeViewTheme.material(Theme.of(context)),
  transform: transformController,
  selectionListenable: selectedId,
  onTogglePersonSelected: (id) => ...,
  nodeBuilder: (context, node) => PedigreeDefaultNodeCard(
    theme: theme,
    node: node,
    avatarBuilder: (_, id, size) => CircleAvatar(...),
    selectedActions: [...],
  ),
);
```

## Publikasi

Ubah `publish_to` di `pubspec.yaml`, tambah LICENSE, lalu `flutter pub publish`.