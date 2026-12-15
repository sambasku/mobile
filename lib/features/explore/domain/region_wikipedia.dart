import 'entities/region.dart';

/// URL Wikipedia untuk wilayah.
///
/// Prioritas: `wikipedia_url` dari API. Fallback kecamatan:
/// `https://id.wikipedia.org/wiki/{Nama},_Sambas` (konvensi halaman ID).
Uri? wikipediaUriForRegion(Region region) {
  final stored = region.wikipediaUrl?.trim();
  if (stored != null && stored.isNotEmpty) {
    final uri = Uri.tryParse(stored);
    if (uri != null && uri.isScheme('https')) return uri;
  }
  if (region.type != RegionType.kecamatan) return null;
  final title = '${region.name.replaceAll(' ', '_')},_Sambas';
  return Uri.parse('https://id.wikipedia.org/wiki/$title');
}
