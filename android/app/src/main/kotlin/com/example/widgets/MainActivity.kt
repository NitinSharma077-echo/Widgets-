package com.example.widgets

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.camera2.CameraManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Environment
import android.os.StatFs
import es.antonborri.home_widget.HomeWidgetPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channel = "com.example.widgets/device"
    private var torchOn = false
    private var cameraId: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        HomeWidgetPlugin.getInstance(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {

                    "getBatteryTemperature" -> {
                        try {
                            val intent = registerReceiver(null,
                                IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                            val raw = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1) ?: -1
                            result.success(if (raw != -1) raw / 10.0 else null)
                        } catch (e: Exception) { result.error("ERR", e.message, null) }
                    }

                    "getStorageInfo" -> {
                        try {
                            val stat = StatFs(Environment.getDataDirectory().path)
                            val total = stat.blockCountLong * stat.blockSizeLong
                            val free  = stat.availableBlocksLong * stat.blockSizeLong
                            result.success(mapOf("total" to total,
                                "used" to (total - free), "free" to free))
                        } catch (e: Exception) { result.error("ERR", e.message, null) }
                    }

                    "getRamInfo" -> {
                        try {
                            val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                            val mem = ActivityManager.MemoryInfo()
                            am.getMemoryInfo(mem)
                            result.success(mapOf("total" to mem.totalMem,
                                "available" to mem.availMem))
                        } catch (e: Exception) { result.error("ERR", e.message, null) }
                    }

                    "toggleTorch" -> {
                        try {
                            val on = call.argument<Boolean>("on") ?: false
                            val cm = getSystemService(Context.CAMERA_SERVICE) as CameraManager
                            if (cameraId == null) cameraId = cm.cameraIdList.firstOrNull()
                            cameraId?.let {
                                cm.setTorchMode(it, on)
                                torchOn = on
                            }
                            result.success(torchOn)
                        } catch (e: Exception) { result.error("ERR", e.message, null) }
                    }

                    "openSettings" -> {
                        try {
                            val action = call.argument<String>("action") ?: ""
                            val intent = Intent(action).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                                // For some settings, provide a Uri
                                if (action == "android.settings.APP_SETTINGS") {
                                    data = Uri.parse("package:$packageName")
                                }
                            }
                            startActivity(intent)
                            result.success(null)
                        } catch (e: Exception) { result.error("ERR", e.message, null) }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
