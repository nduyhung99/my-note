package io.github.nduyhung99.my_note

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews

class NotesWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, widgetIds: IntArray) {
        manager.updateAppWidget(widgetIds, views(context))
    }

    companion object {
        private const val PREFS = "my_note_widget"

        fun setNote(context: Context, id: String?, title: String?, body: String?) {
            val preferences = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            if (preferences.getString("id", null) != id ||
                preferences.getString("title", null) != title ||
                preferences.getString("body", null) != body
            ) {
                preferences.edit().putString("id", id).putString("title", title)
                    .putString("body", body).apply()
            }
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, NotesWidget::class.java))
            if (ids.isNotEmpty()) manager.updateAppWidget(ids, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val preferences = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val id = preferences.getString("id", null)
            val title = preferences.getString("title", null)
            val body = preferences.getString("body", null)
            val route = Uri.Builder().scheme("mynote")
            val link = if (id == null) route.authority("home").build()
                else route.authority("note").appendPath(id).build()
            val launch = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = link
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pending = PendingIntent.getActivity(
                context, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
            return RemoteViews(context.packageName, R.layout.notes_widget).apply {
                setTextViewText(R.id.widget_title, title ?: context.getString(R.string.widget_empty_title))
                setTextViewText(R.id.widget_body, if (id == null) context.getString(R.string.widget_empty_body) else body)
                setViewVisibility(R.id.widget_body, if (id != null && body.isNullOrBlank()) View.GONE else View.VISIBLE)
                setOnClickPendingIntent(R.id.widget_root, pending)
            }
        }
    }
}
