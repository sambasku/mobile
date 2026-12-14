import XCTest
@testable import Runner

/// Kontrak tanggal galeri share video (#471).
final class ShareVideoGalleryDatesTests: XCTestCase {
  func testFileDateAttributes_useSameNowForCreationAndModification() {
    let now = Date(timeIntervalSince1970: 1_797_212_467)
    let attrs = ShareVideoGalleryDates.fileDateAttributes(now: now)

    XCTAssertEqual(attrs[.creationDate], now)
    XCTAssertEqual(attrs[.modificationDate], now)

    let stock = Date(
      timeIntervalSince1970: TimeInterval(ShareVideoGalleryDates.legacyStockDateTakenMs) / 1000.0
    )
    XCTAssertNotEqual(attrs[.creationDate], stock)
  }

  func testParseSavePath_rejectsNilEmptyAndWhitespace() {
    XCTAssertNil(ShareVideoGalleryDates.parseSavePath(from: nil))
    XCTAssertNil(ShareVideoGalleryDates.parseSavePath(from: [:]))
    XCTAssertNil(ShareVideoGalleryDates.parseSavePath(from: ["path": ""]))
    XCTAssertNil(ShareVideoGalleryDates.parseSavePath(from: ["path": "   "]))
    XCTAssertNil(ShareVideoGalleryDates.parseSavePath(from: ["path": 12]))
  }

  func testParseSavePath_acceptsNonEmptyPath() {
    XCTAssertEqual(
      ShareVideoGalleryDates.parseSavePath(from: ["path": "/tmp/out.mp4"]),
      "/tmp/out.mp4"
    )
    XCTAssertEqual(
      ShareVideoGalleryDates.parseSavePath(from: ["path": "  /tmp/a.mp4  "]),
      "/tmp/a.mp4"
    )
  }
}
