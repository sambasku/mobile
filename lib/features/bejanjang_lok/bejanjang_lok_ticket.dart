import 'package:dio/dio.dart';

/// Ambil tiket kota. Gagal = string kosong, game tetap dibuka offline.
abstract final class BejanjangLokTicket {
  static Future<({String ticket, String relayUrl})> fetch({
    required Dio dio,
    String? accessToken,
  }) async {
    try {
      final res = await dio.post<Map<String, dynamic>>(
        '/api/v1/bejanjang-lok/ticket',
        options: Options(
          headers: {
            if (accessToken != null && accessToken.isNotEmpty)
              'Authorization': 'Bearer $accessToken',
          },
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );
      final data = res.data?['data'];
      if (data is! Map) return (ticket: '', relayUrl: '');
      final ticket = data['ticket'];
      final relay = data['relay_url'];
      if (ticket is! String || ticket.isEmpty || ticket.length > 2048) {
        return (ticket: '', relayUrl: '');
      }
      return (
        ticket: ticket,
        relayUrl: _safeRelay(relay),
      );
    } on DioException {
      return (ticket: '', relayUrl: '');
    }
  }

  static String _safeRelay(Object? relay) {
    if (relay is! String) return '';
    if (relay.startsWith('wss://')) return relay;
    if (relay.startsWith('ws://127.0.0.1') || relay.startsWith('ws://localhost')) {
      return relay;
    }
    return '';
  }
}
