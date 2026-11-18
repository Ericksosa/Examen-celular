package com.examenencelular.examen_app

import android.app.ActivityManager
import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Native side of the student mode (Modo Aula):
 *
 * - "examen/window": tells when the app shares the screen with another app
 *   (split screen, freeform window, picture-in-picture).
 *   "isSplit" -> Boolean; calls "splitChanged"(Boolean).
 * - "examen/lock": exam lock (PLAN 2.7). "lock" / "state" -> "on" (pinned
 *   and no screenshots), "partial" (no screenshots, not pinned: the student
 *   declined or pinning is off) or "none"; "unlock".
 *   Pinning without being a device owner always asks the student, and they
 *   can leave it (back + recents); "state" lets the panel see that.
 */
class MainActivity : FlutterActivity() {
    private var window: MethodChannel? = null
    private var lock: MethodChannel? = null
    private var secure = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        window = MethodChannel(messenger, "examen/window").also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSplit" -> result.success(isSplit())
                    else -> result.notImplemented()
                }
            }
        }
        lock = MethodChannel(messenger, "examen/lock").also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "lock" -> {
                        startExamLock()
                        result.success(lockState())
                    }
                    "state" -> result.success(lockState())
                    "unlock" -> {
                        stopExamLock()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun startExamLock() {
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        secure = true
        try {
            startLockTask()
        } catch (e: Exception) {
            // Pinning not allowed on this device: FLAG_SECURE still applies.
        }
    }

    private fun stopExamLock() {
        try {
            if (isPinned()) stopLockTask()
        } catch (e: Exception) {
            // Not pinned.
        }
        getWindow().clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        secure = false
    }

    private fun isPinned(): Boolean {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            am.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
        } else {
            @Suppress("DEPRECATION")
            am.isInLockTaskMode
        }
    }

    private fun lockState(): String = when {
        secure && isPinned() -> "on"
        secure -> "partial"
        else -> "none"
    }

    private fun isSplit(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
            (isInMultiWindowMode || isInPictureInPictureMode)

    override fun onMultiWindowModeChanged(isInMultiWindowMode: Boolean, newConfig: Configuration) {
        super.onMultiWindowModeChanged(isInMultiWindowMode, newConfig)
        window?.invokeMethod("splitChanged", isSplit())
    }

    override fun onPictureInPictureModeChanged(isInPictureInPictureMode: Boolean, newConfig: Configuration) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        window?.invokeMethod("splitChanged", isSplit())
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        window?.setMethodCallHandler(null)
        lock?.setMethodCallHandler(null)
        window = null
        lock = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
