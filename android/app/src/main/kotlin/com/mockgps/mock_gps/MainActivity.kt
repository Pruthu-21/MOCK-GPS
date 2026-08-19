package com.mockgps.mock_gps

import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.mockgps/location"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startMockLocation" -> {
                    val lat = call.argument<Double>("lat")
                    val lng = call.argument<Double>("lng")
                    if (lat != null && lng != null) {
                        val intent = Intent(this, MockLocationService::class.java).apply {
                            action = "START_MOCK_LOCATION"
                            putExtra("lat", lat)
                            putExtra("lng", lng)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGS", "Latitude or longitude missing", null)
                    }
                }
                "stopMockLocation" -> {
                    val intent = Intent(this, MockLocationService::class.java).apply {
                        action = "STOP_MOCK_LOCATION"
                    }
                    startService(intent)
                    result.success(null)
                }
                "isMockLocationAppEnabled" -> {
                    result.success(isMockLocationEnabled())
                }
                "openDeveloperOptions" -> {
                    val intent = Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
                    intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    try {
                        startActivity(intent)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("DEV_OPTIONS_FAILED", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isMockLocationEnabled(): Boolean {
        var isMockLocation = false
        try {
            val opsManager = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            isMockLocation = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                opsManager.unsafeCheckOp(AppOpsManager.OPSTR_MOCK_LOCATION, android.os.Process.myUid(), packageName) == AppOpsManager.MODE_ALLOWED
            } else {
                opsManager.checkOp(AppOpsManager.OPSTR_MOCK_LOCATION, android.os.Process.myUid(), packageName) == AppOpsManager.MODE_ALLOWED
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return isMockLocation
    }
}
