package com.iamutaki.sambasku

import android.content.ContentValues
import android.os.Build

/**
 * Tanggal MediaStore untuk video hasil generate share (issue #471).
 *
 * Wajib pakai waktu generate - jangan biarkan scanner mengisi DATE_TAKEN
 * dari `creation_time` video stok (~2020).
 *
 * Nama kolom = string MediaStore (literal) supaya unit test JVM tidak NPE
 * dari stub android.jar.
 */
object ShareVideoGalleryDates {
    const val MIME_TYPE = "video/mp4"

    /** Epoch stok yang pernah bocor ke galeri (#471) - assert test: jangan cocok. */
    const val LEGACY_STOCK_DATE_TAKEN_MS = 1_605_687_555_000L

    // MediaStore.MediaColumns / VideoColumns (stabil).
    const val COL_DISPLAY_NAME = "_display_name"
    const val COL_MIME_TYPE = "mime_type"
    const val COL_DATE_TAKEN = "datetaken"
    const val COL_DATE_ADDED = "date_added"
    const val COL_DATE_MODIFIED = "date_modified"
    const val COL_RELATIVE_PATH = "relative_path"
    const val COL_IS_PENDING = "is_pending"
    const val RELATIVE_PATH_MOVIES = "Movies"

    data class Timestamps(
        val takenMs: Long,
        val addedSec: Long,
        val modifiedSec: Long,
    ) {
        companion object {
            fun forGeneratedAt(nowMs: Long): Timestamps {
                require(nowMs > 0L) { "nowMs harus positif" }
                val sec = nowMs / 1000L
                return Timestamps(takenMs = nowMs, addedSec = sec, modifiedSec = sec)
            }
        }
    }

    /**
     * Kontrak field insert MediaStore (Map) - unit test JVM assert di sini.
     * [pending] true = IS_PENDING 1 (sebelum tulis bytes); false = 0 (setelah).
     */
    fun mediaStoreFields(
        displayName: String,
        nowMs: Long,
        apiAtLeastQ: Boolean,
        pending: Boolean = true,
    ): Map<String, Any> {
        val ts = Timestamps.forGeneratedAt(nowMs)
        val fields =
            linkedMapOf<String, Any>(
                COL_DISPLAY_NAME to displayName,
                COL_MIME_TYPE to MIME_TYPE,
                COL_DATE_TAKEN to ts.takenMs,
                COL_DATE_ADDED to ts.addedSec,
                COL_DATE_MODIFIED to ts.modifiedSec,
            )
        if (apiAtLeastQ) {
            fields[COL_RELATIVE_PATH] = RELATIVE_PATH_MOVIES
            fields[COL_IS_PENDING] = if (pending) 1 else 0
        }
        return fields
    }

    fun insertValues(
        displayName: String,
        nowMs: Long,
        sdkInt: Int = Build.VERSION.SDK_INT,
    ): ContentValues =
        toContentValues(
            mediaStoreFields(
                displayName = displayName,
                nowMs = nowMs,
                apiAtLeastQ = sdkInt >= Build.VERSION_CODES.Q,
                pending = true,
            ),
        )

    fun clearPendingValues(nowMs: Long): ContentValues {
        val ts = Timestamps.forGeneratedAt(nowMs)
        return ContentValues().apply {
            put(COL_IS_PENDING, 0)
            put(COL_DATE_TAKEN, ts.takenMs)
            put(COL_DATE_ADDED, ts.addedSec)
            put(COL_DATE_MODIFIED, ts.modifiedSec)
        }
    }

    private fun toContentValues(fields: Map<String, Any>): ContentValues =
        ContentValues().apply {
            for ((key, value) in fields) {
                when (value) {
                    is String -> put(key, value)
                    is Int -> put(key, value)
                    is Long -> put(key, value)
                    else -> put(key, value.toString())
                }
            }
        }
}
