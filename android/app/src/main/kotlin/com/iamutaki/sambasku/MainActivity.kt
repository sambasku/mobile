@file:OptIn(UnstableApi::class)

package com.iamutaki.sambasku

import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.BitmapOverlay
import androidx.media3.effect.OverlayEffect
import androidx.media3.effect.Presentation
import androidx.media3.effect.TextureOverlay
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.Transformer
import com.google.common.collect.ImmutableList
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {
    private val channelName = "sambasku/share_video"
    private val photoPickerChannelName = "sambasku/android_photo_picker"
    private val bejanjangLokChannelName = "sambasku/bejanjang_lok"
    private var transformer: Transformer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Issue mobile#385: aktifkan Android Photo Picker hanya di Android 13+
        // yang benar-benar punya handler ACTION_PICK_IMAGES. Di Android <= 12
        // (mis. Vivo Y12 Funtouch OS 9 / Android 11), PickVisualMedia jatuh ke
        // backport/ACTION_OPEN_DOCUMENT yang sering gagal di ROM OEM; pakai
        // ACTION_GET_CONTENT yang tetap tanpa izin READ_MEDIA_*.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, photoPickerChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "isSupported") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val supported =
                    Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                        Intent(MediaStore.ACTION_PICK_IMAGES)
                            .resolveActivity(packageManager) != null
                result.success(supported)
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, bejanjangLokChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val id = call.argument<String>("id") ?: call.argument<String>("city")
                val packPath = call.argument<String>("packPath")
                val apiUrl = call.argument<String>("apiUrl").orEmpty()
                val relayUrl = call.argument<String>("relayUrl").orEmpty()
                val ticket = call.argument<String>("ticket").orEmpty()
                if (id == null || packPath == null || !File(packPath).isFile) {
                    result.error("pack_missing", "paket peta tidak ada", null)
                    return@setMethodCallHandler
                }
                openBejanjangLok(id, packPath, apiUrl, relayUrl, ticket)
                result.success(null)
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "compose" -> {
                        val videoPath = call.argument<String>("videoPath")
                        val overlayPath = call.argument<String>("overlayPngPath")
                        val outputPath = call.argument<String>("outputPath")
                        val maxSeconds = call.argument<Int>("maxSeconds") ?: 15
                        if (videoPath == null || overlayPath == null || outputPath == null) {
                            result.error("bad_args", "argumen compose tidak lengkap", null)
                            return@setMethodCallHandler
                        }
                        compose(videoPath, overlayPath, outputPath, maxSeconds, result)
                    }
                    // Issue mobile#471: simpan dengan DATE_TAKEN = sekarang, jangan
                    // biarkan Gal/MediaStore ambil creation_time stok (~2020).
                    "saveToGallery" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrEmpty()) {
                            result.error("bad_args", "path video kosong", null)
                            return@setMethodCallHandler
                        }
                        Thread {
                            try {
                                saveVideoToGallery(path)
                                Handler(Looper.getMainLooper()).post { result.success(null) }
                            } catch (e: Exception) {
                                Handler(Looper.getMainLooper()).post {
                                    result.error("save", e.message, null)
                                }
                            }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // Orientasi sebelum game dibuka; null = tidak sedang menunggu game ditutup.
    private var orientationBeforeGame: Int? = null

    private fun openBejanjangLok(
        id: String,
        packPath: String,
        apiUrl: String,
        relayUrl: String,
        ticket: String,
    ) {
        // Game selalu landscape. Kalau HP rebah saat game ditutup, sensor tidak
        // memutar balik dan app ikut miring; kunci portrait sampai app tampil.
        if (orientationBeforeGame == null &&
            resources.configuration.orientation == Configuration.ORIENTATION_PORTRAIT
        ) {
            orientationBeforeGame = requestedOrientation
            requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
        }
        startActivity(BejanjangLokActivity.intent(this, id, packPath, apiUrl, relayUrl, ticket))
    }

    override fun onResume() {
        super.onResume()
        val previous = orientationBeforeGame ?: return
        orientationBeforeGame = null
        Handler(Looper.getMainLooper()).postDelayed({ requestedOrientation = previous }, 1000)
    }

    private fun compose(
        videoPath: String,
        overlayPath: String,
        outputPath: String,
        maxSeconds: Int,
        result: MethodChannel.Result,
    ) {
        // Issue #165: decode bounds dulu, turunkan inSampleSize supaya
        // sisi panjang <= 1920 px (overlay dirender pixelRatio 2x di Dart,
        // full-res bisa 2160x2880 = ~25 MB bitmap).
        val bitmap = decodeOverlayScaled(overlayPath)
        if (bitmap == null) {
            result.error("no_overlay", "overlay PNG gagal dibaca", null)
            return
        }
        val overlay: TextureOverlay = BitmapOverlay.createStaticBitmapOverlay(bitmap)
        val overlayEffect = OverlayEffect(ImmutableList.of(overlay))
        val width = evenDimension(bitmap.width)
        val height = evenDimension(bitmap.height)
        val presentation =
            Presentation.createForWidthAndHeight(
                width,
                height,
                Presentation.LAYOUT_SCALE_TO_FIT_WITH_CROP,
            )
        val clipping =
            MediaItem.ClippingConfiguration.Builder()
                .setEndPositionMs(maxSeconds * 1000L)
                .build()
        val mediaItem =
            MediaItem.Builder()
                .setUri(Uri.fromFile(File(videoPath)))
                .setClippingConfiguration(clipping)
                .build()
        val edited =
            EditedMediaItem.Builder(mediaItem)
                .setRemoveAudio(true)
                .setEffects(Effects(listOf(), listOf(presentation, overlayEffect)))
                .build()

        val outFile = File(outputPath)
        if (outFile.exists()) outFile.delete()

        val main = Handler(Looper.getMainLooper())
        val active =
            Transformer.Builder(this)
                .setVideoMimeType(MimeTypes.VIDEO_H264)
                .addListener(
                    object : Transformer.Listener {
                        override fun onCompleted(composition: Composition, exportResult: ExportResult) {
                            transformer = null
                            // #471: mtime = sekarang supaya share sheet / Gal tidak
                            // mewarisi waktu file stok.
                            outFile.setLastModified(System.currentTimeMillis())
                            main.post { result.success(outputPath) }
                        }

                        override fun onError(
                            composition: Composition,
                            exportResult: ExportResult,
                            exportException: ExportException,
                        ) {
                            transformer = null
                            main.post {
                                result.error("export", exportException.message, null)
                            }
                        }
                    },
                )
                .build()
        transformer = active
        active.start(edited, outputPath)
    }

    /** Issue #471: insert MediaStore dengan DATE_* = waktu generate. */
    private fun saveVideoToGallery(path: String) {
        val file = File(path)
        if (!file.isFile || file.length() <= 0L) {
            throw IllegalArgumentException("file video tidak ada")
        }
        val nowMs = System.currentTimeMillis()
        val displayName = file.name.ifBlank { "sambasku-share-$nowMs.mp4" }
        val values = ShareVideoGalleryDates.insertValues(displayName, nowMs)
        val resolver = contentResolver
        val uri =
            resolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("MediaStore insert gagal")
        try {
            resolver.openOutputStream(uri)?.use { out ->
                FileInputStream(file).use { input -> input.copyTo(out) }
            } ?: throw IllegalStateException("gagal buka output MediaStore")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                resolver.update(uri, ShareVideoGalleryDates.clearPendingValues(nowMs), null, null)
            }
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }

    private fun evenDimension(value: Int): Int = maxOf(2, value - (value % 2))

    private companion object {
        const val MAX_OVERLAY_DIM = 1920
    }

    // ponytail: granularity power-of-2 (2880 px turun ke 1440, bukan tepat
    // 1920) - cukup untuk overlay share; kalau butuh presisi, tambah
    // Bitmap.createScaledBitmap setelah decode.
    private fun decodeOverlayScaled(path: String): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
        val longSide = maxOf(bounds.outWidth, bounds.outHeight)
        var sample = 1
        while (longSide / sample > MAX_OVERLAY_DIM) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        return BitmapFactory.decodeFile(path, options)
    }
}
