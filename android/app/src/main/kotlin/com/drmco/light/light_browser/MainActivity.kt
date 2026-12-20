package com.drmco.light.light_browser

import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Environment
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "light/download"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                val manager = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
                when (call.method) {
                    "enqueue" -> {
                        val url = call.argument<String>("url")
                        val filename = call.argument<String>("filename")
                        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                        if (url.isNullOrBlank() || filename.isNullOrBlank() ||
                            !(url.startsWith("https://") || url.startsWith("http://"))) {
                            result.error("INVALID_DOWNLOAD", "A valid HTTP or HTTPS URL and filename are required.", null)
                        } else {
                            try {
                                val request = DownloadManager.Request(Uri.parse(url))
                                    .setTitle(filename)
                                    .setDescription("Downloading with LIGHT")
                                    .setMimeType(mimeType)
                                    .setAllowedOverMetered(true)
                                    .setAllowedOverRoaming(false)
                                    .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
                                    .setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, filename)
                                result.success(manager.enqueue(request))
                            } catch (error: Exception) {
                                result.error("DOWNLOAD_FAILED", error.message, null)
                            }
                        }
                    }
                    "open" -> {
                        val id = call.argument<Number>("id")?.toLong()
                        val mimeType = call.argument<String>("mimeType") ?: "*/*"
                        if (id == null) {
                            result.error("INVALID_ID", "Download ID is missing.", null)
                        } else {
                            try {
                                val uri = manager.getUriForDownloadedFile(id)
                                if (uri == null) {
                                    result.error("NOT_READY", "The download has not completed.", null)
                                } else {
                                    val intent = Intent(Intent.ACTION_VIEW).apply {
                                        setDataAndType(uri, mimeType)
                                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                    }
                                    startActivity(intent)
                                    result.success(true)
                                }
                            } catch (error: Exception) {
                                result.error("OPEN_FAILED", error.message, null)
                            }
                        }
                    }
                    "status" -> {
                        val id = call.argument<Number>("id")?.toLong()
                        if (id == null) {
                            result.error("INVALID_ID", "Download ID is missing.", null)
                        } else {
                            val cursor = manager.query(DownloadManager.Query().setFilterById(id))
                            cursor.use {
                                if (!it.moveToFirst()) result.success(mapOf("status" to "Missing", "downloaded" to 0L, "total" to -1L))
                                else {
                                    val state = it.getInt(it.getColumnIndexOrThrow(DownloadManager.COLUMN_STATUS))
                                    val reason = it.getInt(it.getColumnIndexOrThrow(DownloadManager.COLUMN_REASON))
                                    val downloaded = it.getLong(it.getColumnIndexOrThrow(DownloadManager.COLUMN_BYTES_DOWNLOADED_SO_FAR))
                                    val total = it.getLong(it.getColumnIndexOrThrow(DownloadManager.COLUMN_TOTAL_SIZE_BYTES))
                                    val label = when (state) {
                                        DownloadManager.STATUS_PENDING -> "Pending"
                                        DownloadManager.STATUS_RUNNING -> "Downloading"
                                        DownloadManager.STATUS_PAUSED -> "Paused"
                                        DownloadManager.STATUS_SUCCESSFUL -> "Completed"
                                        DownloadManager.STATUS_FAILED -> "Failed"
                                        else -> "Unknown"
                                    }
                                    result.success(mapOf("status" to label, "reason" to reason, "downloaded" to downloaded, "total" to total))
                                }
                            }
                        }
                    }
                    "remove" -> {
                        val id = call.argument<Number>("id")?.toLong()
                        if (id == null) {
                            result.error("INVALID_ID", "Download ID is missing.", null)
                        } else {
                            manager.remove(id)
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
