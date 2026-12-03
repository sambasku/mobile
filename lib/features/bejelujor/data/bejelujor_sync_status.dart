/// Keadaan sinkron satu silsilah untuk ditampilkan di UI.
class BejelujorSyncStatus {
  const BejelujorSyncStatus({required this.pending, required this.syncing});

  /// Jumlah perubahan lokal yang belum terkirim ke server.
  final int pending;

  /// True selama pull atau flush berjalan.
  final bool syncing;
}
