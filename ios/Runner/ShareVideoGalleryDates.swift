import Foundation
import Photos

/// Tanggal file / Photos untuk video hasil generate share (issue #471).
/// Wajib waktu generate - jangan warisi metadata stok (~2020).
enum ShareVideoGalleryDates {
  /// Epoch stok yang pernah bocor - assert test: jangan cocok.
  static let legacyStockDateTakenMs: Int64 = 1_605_687_555_000

  static func fileDateAttributes(now: Date = Date()) -> [FileAttributeKey: Date] {
    [.creationDate: now, .modificationDate: now]
  }

  static func applyCreationDate(
    to request: PHAssetChangeRequest,
    now: Date = Date()
  ) {
    request.creationDate = now
  }

  /// Parse argumen `saveToGallery` dari MethodChannel.
  static func parseSavePath(from args: [String: Any]?) -> String? {
    guard let path = args?["path"] as? String else { return nil }
    let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
  }
}
