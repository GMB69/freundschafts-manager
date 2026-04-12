package com.example.freundschafts_manager

import android.content.ContentUris
import android.content.Context
import android.provider.CalendarContract
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.*

class CalendarPlugin(private val context: Context) : MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getCalendars" -> getCalendars(result)
            "getEvents" -> {
                val calendarId = call.argument<Int>("calendarId") ?: run {
                    result.error("INVALID_ARGS", "calendarId required", null)
                    return
                }
                getEvents(calendarId.toLong(), result)
            }
            else -> result.notImplemented()
        }
    }

    private fun getCalendars(result: MethodChannel.Result) {
        val calendars = mutableListOf<Map<String, Any?>>()
        val projection = arrayOf(
            CalendarContract.Calendars._ID,
            CalendarContract.Calendars.CALENDAR_DISPLAY_NAME,
            CalendarContract.Calendars.CALENDAR_COLOR
        )
        context.contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI,
            projection, null, null, null
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                val id = cursor.getLong(0)
                val name = cursor.getString(1) ?: ""
                val color = cursor.getInt(2)
                calendars.add(mapOf("id" to id.toInt(), "name" to name, "color" to color))
            }
        }
        result.success(calendars)
    }

    private fun getEvents(calendarId: Long, result: MethodChannel.Result) {
        val events = mutableListOf<Map<String, Any?>>()
        val sdf = SimpleDateFormat("dd.MM", Locale.getDefault())
        val projection = arrayOf(
            CalendarContract.Events._ID,
            CalendarContract.Events.TITLE,
            CalendarContract.Events.DTSTART
        )
        val selection = "${CalendarContract.Events.CALENDAR_ID} = ?"
        val selectionArgs = arrayOf(calendarId.toString())

        context.contentResolver.query(
            CalendarContract.Events.CONTENT_URI,
            projection, selection, selectionArgs, null
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                val title = cursor.getString(1) ?: ""
                val dtStart = cursor.getLong(2)
                val dateStr = if (dtStart > 0) sdf.format(Date(dtStart)) else ""
                events.add(mapOf("title" to title, "date" to dateStr))
            }
        }
        result.success(events)
    }
}
