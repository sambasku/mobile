/// Query `?comments=1` - dari feed komentar: buka sheet komentar di halaman
/// target setelah navigasi.
const kOpenCommentsQueryKey = 'comments';
const kOpenCommentsQueryValue = '1';

/// True bila URI meminta sheet komentar dibuka otomatis.
bool queryRequestsOpenComments(Map<String, String> query) {
  final raw = (query[kOpenCommentsQueryKey] ?? '').toLowerCase();
  return raw == kOpenCommentsQueryValue || raw == 'true' || raw == 'yes';
}

/// Sisip `comments=1` ke [path] (relatif OK). Query yang sudah ada tetap.
String pathWithOpenComments(String path) {
  final uri = Uri.parse(path);
  return uri
      .replace(
        queryParameters: {
          ...uri.queryParameters,
          kOpenCommentsQueryKey: kOpenCommentsQueryValue,
        },
      )
      .toString();
}
