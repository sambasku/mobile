package com.iamutaki.sambasku

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Unit test kontrak tanggal galeri share video (#471). */
class ShareVideoGalleryDatesTest {
    @Test
    fun forGeneratedAt_takenMsEqualsNow_notStockEpoch() {
        val nowMs = 1_797_212_467_000L // 2026-12-14
        val ts = ShareVideoGalleryDates.Timestamps.forGeneratedAt(nowMs)

        assertEquals(nowMs, ts.takenMs)
        assertEquals(nowMs / 1000L, ts.addedSec)
        assertEquals(nowMs / 1000L, ts.modifiedSec)
        assertNotEquals(ShareVideoGalleryDates.LEGACY_STOCK_DATE_TAKEN_MS, ts.takenMs)
    }

    @Test(expected = IllegalArgumentException::class)
    fun forGeneratedAt_rejectsNonPositive() {
        ShareVideoGalleryDates.Timestamps.forGeneratedAt(0L)
    }

    @Test
    fun mediaStoreFields_apiQ_setsDateTakenToGenerateTimeAndPending() {
        val nowMs = 1_797_212_467_847L
        val fields =
            ShareVideoGalleryDates.mediaStoreFields(
                displayName = "sambasku-share-1.mp4",
                nowMs = nowMs,
                apiAtLeastQ = true,
                pending = true,
            )

        assertEquals("sambasku-share-1.mp4", fields[ShareVideoGalleryDates.COL_DISPLAY_NAME])
        assertEquals(ShareVideoGalleryDates.MIME_TYPE, fields[ShareVideoGalleryDates.COL_MIME_TYPE])
        assertEquals(nowMs, fields[ShareVideoGalleryDates.COL_DATE_TAKEN])
        assertEquals(nowMs / 1000L, fields[ShareVideoGalleryDates.COL_DATE_ADDED])
        assertEquals(nowMs / 1000L, fields[ShareVideoGalleryDates.COL_DATE_MODIFIED])
        assertEquals(1, fields[ShareVideoGalleryDates.COL_IS_PENDING])
        assertEquals(
            ShareVideoGalleryDates.RELATIVE_PATH_MOVIES,
            fields[ShareVideoGalleryDates.COL_RELATIVE_PATH],
        )
        assertNotEquals(
            ShareVideoGalleryDates.LEGACY_STOCK_DATE_TAKEN_MS,
            fields[ShareVideoGalleryDates.COL_DATE_TAKEN],
        )
    }

    @Test
    fun mediaStoreFields_preQ_omitsPendingAndRelativePath() {
        val fields =
            ShareVideoGalleryDates.mediaStoreFields(
                displayName = "out.mp4",
                nowMs = 1_700_000_000_000L,
                apiAtLeastQ = false,
            )

        assertTrue(!fields.containsKey(ShareVideoGalleryDates.COL_IS_PENDING))
        assertTrue(!fields.containsKey(ShareVideoGalleryDates.COL_RELATIVE_PATH))
        assertEquals(1_700_000_000_000L, fields[ShareVideoGalleryDates.COL_DATE_TAKEN])
    }

    @Test
    fun mediaStoreFields_clearPending_keepsGenerateDates() {
        val nowMs = 1_797_212_500_000L
        val fields =
            ShareVideoGalleryDates.mediaStoreFields(
                displayName = "out.mp4",
                nowMs = nowMs,
                apiAtLeastQ = true,
                pending = false,
            )

        assertEquals(0, fields[ShareVideoGalleryDates.COL_IS_PENDING])
        assertEquals(nowMs, fields[ShareVideoGalleryDates.COL_DATE_TAKEN])
    }
}
