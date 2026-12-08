package com.example.torrentflow

import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.documentfile.provider.DocumentFile
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {

    companion object {
        private const val CHANNEL = "torrentflow/storage"
        private const val FOLDER_PICKER_REQUEST = 7401
    }

    private var pendingFolderResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "pickCustomFolder" -> {
                    pickCustomFolder(result)
                }

                "publishCompletedTorrent" -> {
                    val sourcePath = call.argument<String>("sourcePath")
                    val destinationUri = call.argument<String>("destinationUri")

                    if (sourcePath.isNullOrBlank()) {
                        result.error(
                            "INVALID_PATH",
                            "The completed torrent path is missing.",
                            null
                        )
                    } else {
                        Thread {
                            try {
                                val source = File(sourcePath)

                                if (!source.exists()) {
                                    throw IllegalArgumentException(
                                        "The source download does not exist: $sourcePath"
                                    )
                                }

                                val copiedFiles = if (destinationUri == null) {
                                    publishToDownloads(source)
                                } else {
                                    publishToCustomFolder(
                                        source,
                                        Uri.parse(destinationUri)
                                    )
                                }

                                runOnUiThread {
                                    result.success(copiedFiles)
                                }
                            } catch (error: Exception) {
                                runOnUiThread {
                                    result.error(
                                        "PUBLISH_FAILED",
                                        error.message ?: "Could not publish completed files.",
                                        null
                                    )
                                }
                            }
                        }.start()
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun pickCustomFolder(result: MethodChannel.Result) {
        if (pendingFolderResult != null) {
            result.error(
                "PICKER_BUSY",
                "The folder picker is already open.",
                null
            )
            return
        }

        pendingFolderResult = result

        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
            )
        }

        try {
            startActivityForResult(intent, FOLDER_PICKER_REQUEST)
        } catch (error: Exception) {
            pendingFolderResult = null
            result.error(
                "PICKER_ERROR",
                error.message ?: "Could not open the folder picker.",
                null
            )
        }
    }

    @Deprecated("Deprecated in Android, retained for folder picker result compatibility.")
    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode != FOLDER_PICKER_REQUEST) return

        val result = pendingFolderResult
        pendingFolderResult = null

        if (resultCode != RESULT_OK || data?.data == null) {
            result?.success(null)
            return
        }

        val uri = data.data!!

        try {
            val flags = data.flags and (
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                )

            contentResolver.takePersistableUriPermission(uri, flags)

            result?.success(uri.toString())
        } catch (error: Exception) {
            result?.error(
                "PERMISSION_ERROR",
                error.message ?: "Could not retain access to the selected folder.",
                null
            )
        }
    }

    private fun publishToDownloads(source: File): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            throw UnsupportedOperationException(
                "The default Downloads publishing destination requires Android 10 or newer. Select a folder instead."
            )
        }

        val basePath = "Download/TorrentFlow"
        return copyToMediaStore(source, basePath)
    }

    private fun copyToMediaStore(source: File, relativePath: String): Int {
        if (source.isDirectory) {
            var count = 0

            val children = source.listFiles()
                ?: throw IllegalStateException("Cannot read ${source.absolutePath}")

            for (child in children) {
                val childPath = "$relativePath/${source.name}"
                count += copyToMediaStore(child, childPath)
            }

            return count
        }

        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, source.name)
            put(MediaStore.MediaColumns.MIME_TYPE, getMimeType(source))
            put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }

        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
        val destinationUri = contentResolver.insert(collection, values)
            ?: throw IllegalStateException("Could not create destination file ${source.name}")

        try {
            contentResolver.openOutputStream(destinationUri, "w").use { output ->
                if (output == null) {
                    throw IllegalStateException("Could not open destination file ${source.name}")
                }

                FileInputStream(source).use { input ->
                    input.copyTo(output)
                }
            }

            val completedValues = ContentValues().apply {
                put(MediaStore.MediaColumns.IS_PENDING, 0)
            }

            contentResolver.update(
                destinationUri,
                completedValues,
                null,
                null
            )

            return 1
        } catch (error: Exception) {
            contentResolver.delete(destinationUri, null, null)
            throw error
        }
    }

    private fun publishToCustomFolder(source: File, treeUri: Uri): Int {
        val root = DocumentFile.fromTreeUri(this, treeUri)
            ?: throw IllegalStateException("The selected folder is no longer available.")

        if (!root.canWrite()) {
            throw SecurityException("TorrentFlow cannot write to the selected folder.")
        }

        return copyToDocumentTree(source, root)
    }

    private fun copyToDocumentTree(
        source: File,
        destination: DocumentFile
    ): Int {
        if (source.isDirectory) {
            val directory = destination.findFile(source.name)
                ?: destination.createDirectory(source.name)
                ?: throw IllegalStateException(
                    "Could not create folder ${source.name}"
                )

            var count = 0

            val children = source.listFiles()
                ?: throw IllegalStateException("Cannot read ${source.absolutePath}")

            for (child in children) {
                count += copyToDocumentTree(child, directory)
            }

            return count
        }

        val existing = destination.findFile(source.name)
        if (existing != null) {
            // Do not overwrite a user's existing file.
            throw IllegalStateException(
                "A file named ${source.name} already exists in the selected folder."
            )
        }

        val outputFile = destination.createFile(
            getMimeType(source),
            source.name
        ) ?: throw IllegalStateException(
            "Could not create ${source.name} in the selected folder."
        )

        try {
            contentResolver.openOutputStream(outputFile.uri, "w").use { output ->
                if (output == null) {
                    throw IllegalStateException("Could not open ${source.name}")
                }

                FileInputStream(source).use { input ->
                    input.copyTo(output)
                }
            }

            return 1
        } catch (error: Exception) {
            outputFile.delete()
            throw error
        }
    }

    private fun getMimeType(file: File): String {
        val extension = file.extension.lowercase()
        return MimeTypeMap.getSingleton()
            .getMimeTypeFromExtension(extension)
            ?: "application/octet-stream"
    }
}