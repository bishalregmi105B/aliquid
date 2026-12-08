package dev.ashlya.aliquid_example

import android.os.Build
import android.os.Bundle
import android.view.Surface
import android.view.SurfaceHolder
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterSurfaceView
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.android.TransparencyMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Low-level Android Kotlin optimizations for 120Hz/144Hz Liquid Glass rendering:
 * - Forces hardware-composited SurfaceView + opaque layer (SurfaceFlinger HWC fast path)
 * - Unlocks maximum supported display refresh mode (preferredDisplayModeId + Surface.setFrameRate)
 * - Clears redundant Android window background overdraw after the first Flutter frame renders
 * - Enables edge-to-edge system bars cleanly behind translucent GlassAppBar & GlassNavigationBar
 */
class MainActivity : FlutterActivity() {
    private var maxDisplayHz: Float = 60f

    override fun getRenderMode(): RenderMode = RenderMode.surface

    override fun getTransparencyMode(): TransparencyMode = TransparencyMode.opaque

    override fun onCreate(savedInstanceState: Bundle?) {
        WindowCompat.setDecorFitsSystemWindows(window, false)
        window.addFlags(WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED)
        super.onCreate(savedInstanceState)
        unlockMaxRefreshRate()
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        unlockMaxRefreshRate()
    }

    override fun onFlutterSurfaceViewCreated(flutterSurfaceView: FlutterSurfaceView) {
        super.onFlutterSurfaceViewCreated(flutterSurfaceView)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            flutterSurfaceView.holder.addCallback(object : SurfaceHolder.Callback {
                override fun surfaceCreated(holder: SurfaceHolder) {
                    applySurfaceFrameRate(holder.surface)
                }

                override fun surfaceChanged(
                    holder: SurfaceHolder,
                    format: Int,
                    width: Int,
                    height: Int,
                ) {
                    applySurfaceFrameRate(holder.surface)
                }

                override fun surfaceDestroyed(holder: SurfaceHolder) = Unit
            })
        }
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        // Eliminate extra Android Window fill overdraw once FlutterSurfaceView owns pixels.
        window.setBackgroundDrawable(null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "aliquid/performance",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getRefreshRate" -> result.success(maxDisplayHz.toDouble())
                "setSustainedPerformance" -> {
                    val enable = call.argument<Boolean>("enabled") ?: false
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                        window.setSustainedPerformanceMode(enable)
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun unlockMaxRefreshRate() {
        val currentDisplay = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay
        } ?: return

        val modes = currentDisplay.supportedModes
        val active = currentDisplay.mode
        val bestMode = modes
            .filter {
                it.physicalWidth == active.physicalWidth &&
                    it.physicalHeight == active.physicalHeight
            }
            .maxByOrNull { it.refreshRate }
            ?: modes.maxByOrNull { it.refreshRate }
            ?: return

        maxDisplayHz = bestMode.refreshRate
        val params = window.attributes
        params.preferredDisplayModeId = bestMode.modeId
        params.preferredRefreshRate = bestMode.refreshRate
        window.attributes = params
    }

    private fun applySurfaceFrameRate(surface: Surface) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                surface.setFrameRate(
                    maxDisplayHz,
                    Surface.FRAME_RATE_COMPATIBILITY_FIXED_SOURCE,
                    Surface.CHANGE_FRAME_RATE_ALWAYS,
                )
            } catch (_: Throwable) {
            }
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                surface.setFrameRate(
                    maxDisplayHz,
                    Surface.FRAME_RATE_COMPATIBILITY_FIXED_SOURCE,
                )
            } catch (_: Throwable) {
            }
        }
    }
}
