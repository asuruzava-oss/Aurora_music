package com.aurora.music

import android.content.ContentUris
import android.content.ContentValues
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import java.io.File
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channel = "com.aurora.music/audio_query"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "querySongs" -> result.success(querySongs())
                    "insertAudio" -> result.success(insertAudio(call))
                    else -> result.notImplemented()
                }
            }
    }

    private fun querySongs(): List<Map<String, Any?>> {
        val list = mutableListOf<Map<String, Any?>>()
        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.DATA
        )
        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0"
        val sortOrder = "${MediaStore.Audio.Media.TITLE} ASC"

        contentResolver.query(
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            projection,
            selection,
            null,
            sortOrder
        )?.use { cursor ->
            val idCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            val titleCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE)
            val artistCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
            val albumCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)
            val durCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
            val dataCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DATA)

            while (cursor.moveToNext()) {
                val id = cursor.getLong(idCol)
                val duration = cursor.getLong(durCol)
                if (duration < 1000) continue
                val uri = ContentUris.withAppendedId(
                    MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id
                ).toString()
                list.add(
                    mapOf(
                        "id" to id,
                        "title" to (cursor.getString(titleCol) ?: "Unknown"),
                        "artist" to (cursor.getString(artistCol) ?: "Unknown artist"),
                        "album" to (cursor.getString(albumCol) ?: ""),
                        "duration" to duration,
                        "uri" to uri,
                        "data" to cursor.getString(dataCol)
                    )
                )
            }
        }
        return list
    }

    private fun insertAudio(call: io.flutter.plugin.common.MethodCall): String? {
        val path = call.argument<String>("path") ?: return null
        val src = File(path)
        if (!src.exists()) return null

        val values = ContentValues().apply {
            put(MediaStore.Audio.Media.DISPLAY_NAME, src.name)
            put(MediaStore.Audio.Media.TITLE, call.argument<String>("title") ?: src.name)
            put(MediaStore.Audio.Media.ARTIST, call.argument<String>("artist") ?: "Unknown artist")
            put(MediaStore.Audio.Media.ALBUM, call.argument<String>("album") ?: "Aurora Music")
            put(MediaStore.Audio.Media.MIME_TYPE, call.argument<String>("mime") ?: "audio/mpeg")
            put(MediaStore.Audio.Media.DURATION, call.argument<Int>("durationMs")?.toLong() ?: 0L)
            put(MediaStore.Audio.Media.IS_MUSIC, 1)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Audio.Media.RELATIVE_PATH, "Music/Aurora")
            } else {
                val musicDir = android.os.Environment.getExternalStoragePublicDirectory(
                    android.os.Environment.DIRECTORY_MUSIC)
                put(MediaStore.Audio.Media.DATA, File(musicDir, "Aurora/${src.name}").absolutePath)
            }
        }

        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        } else {
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }
        val uri: Uri? = contentResolver.insert(collection, values)
        if (uri == null) return null
        contentResolver.openOutputStream(uri)?.use { out ->
            src.inputStream().use { input -> input.copyTo(out) }
        }
        return uri.toString()
    }
}
