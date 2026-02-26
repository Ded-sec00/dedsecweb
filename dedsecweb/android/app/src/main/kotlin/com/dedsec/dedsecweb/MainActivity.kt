package com.dedsec.dedsecweb

import android.content.Intent
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity: FlutterActivity() {
    private val CHANNEL = "dedsecweb/termux"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "runCommand" -> {
                    val command = call.arguments as? String
                    if (command != null) {
                        try {
                            val intent = Intent("com.termux.RUN_COMMAND")
                            intent.setClassName("com.termux", "com.termux.app.RunCommandService")
                            intent.putExtra("com.termux.RUN_COMMAND_PATH", "/data/data/com.termux/files/usr/bin/bash")
                            intent.putExtra("com.termux.RUN_COMMAND_ARGUMENTS", arrayOf("-lc", command))
                            intent.putExtra("com.termux.RUN_COMMAND_WORKDIR", "/data/data/com.termux/files/home")
                            intent.putExtra("com.termux.RUN_COMMAND_BACKGROUND", true)
                            startService(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            Log.e("DedsecWeb", "Failed to start Termux service", e)
                            result.error("SERVICE_ERROR", "Failed to start Termux service: \${e.message}", null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "Command cannot be null", null)
                    }
                }
                "readLog" -> {
                    try {
                        val file = File("/data/data/com.termux/files/home/dedsecweb_logs/latest.log")
                        if (file.exists() && file.canRead()) {
                            val content = file.readText()
                            result.success(content)
                        } else {
                            result.error("FILE_NOT_FOUND", "Log file not found or permission denied.", null)
                        }
                    } catch (e: Exception) {
                        result.error("READ_ERROR", e.message, null)
                    }
                }
                "clearLog" -> {
                    try {
                        val file = File("/data/data/com.termux/files/home/dedsecweb_logs/latest.log")
                        if (file.exists() && file.canWrite()) {
                            file.writeText("")
                            result.success(true)
                        } else {
                            result.error("CLEAR_ERROR", "Log file not writable or does not exist.", null)
                        }
                    } catch (e: Exception) {
                        result.error("CLEAR_ERROR", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
