package com.iamutaki.sambasku

import android.content.Context
import android.content.Intent
import android.os.Bundle
import org.godotengine.godot.GodotActivity

/**
 * Layar game Bejanjang Lok (Godot), di proses `:bejanjang_lok`.
 *
 * APK membawa kode game; isi kota hasil unduhan dikirim lewat `--pack` dan
 * dimuat oleh `boot.gd` (asset-3d/dev/godot).
 */
class BejanjangLokActivity : GodotActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        requestSixtyHertz()
    }

    /** Di layar 90 Hz, frame yang telat jatuh ke 45 FPS; 60 Hz lebih mulus. */
    private fun requestSixtyHertz() {
        @Suppress("DEPRECATION")
        val display = windowManager.defaultDisplay
        val current = display.mode
        val mode =
            display.supportedModes.firstOrNull {
                it.physicalWidth == current.physicalWidth &&
                    it.physicalHeight == current.physicalHeight &&
                    it.refreshRate in 59f..61f
            } ?: return
        window.attributes = window.attributes.apply { preferredDisplayModeId = mode.modeId }
    }

    companion object {
        fun intent(
            context: Context,
            city: String,
            packPath: String,
            apiUrl: String,
            relayUrl: String,
            ticket: String,
        ): Intent =
            Intent(context, BejanjangLokActivity::class.java).putExtra(
                GodotActivity.EXTRA_COMMAND_LINE_PARAMS,
                arrayOf(
                    "--main-pack",
                    "res://bejanjang_boot.pck",
                    "--",
                    "--city=$city",
                    "--pack=$packPath",
                    "--api=$apiUrl",
                    "--relay=$relayUrl",
                    "--ticket=$ticket",
                ),
            )
    }
}
