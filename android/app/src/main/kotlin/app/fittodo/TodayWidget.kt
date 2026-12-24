package app.fittodo

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import androidx.core.widget.RemoteViewsCompat
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

/** Tasks of "Heute" and a button for a new one. */
class TodayWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val tasks = JSONArray(widgetData.getString("today", "[]"))
        val items = RemoteViewsCompat.RemoteCollectionItems.Builder()
        for (i in 0 until tasks.length()) {
            val task = tasks.getJSONObject(i)
            val row = RemoteViews(context.packageName, R.layout.widget_row)
            row.setTextViewText(R.id.title, task.getString("title"))
            row.setInt(R.id.urgency, "setColorFilter", task.getLong("color").toInt())
            val id = task.getString("id")
            row.setOnClickFillInIntent(R.id.check, fill("done", id))
            row.setOnClickFillInIntent(R.id.title, fill("task", id))
            items.addItem(i.toLong(), row)
        }
        val views = RemoteViews(context.packageName, R.layout.widget)
        views.setTextViewText(R.id.header, "Heute · ${tasks.length()}")
        views.setOnClickPendingIntent(R.id.header, relay(context, "fittodo://today", false))
        views.setOnClickPendingIntent(R.id.add, relay(context, "fittodo://add", false))
        // Rows fill in their own address.
        views.setPendingIntentTemplate(R.id.list, relay(context, null, true))
        views.setEmptyView(R.id.list, R.id.empty)
        for (id in appWidgetIds) {
            RemoteViewsCompat.setRemoteAdapter(context, views, id, R.id.list, items.build())
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    private fun fill(action: String, id: String) =
        Intent().setData(Uri.parse("fittodo://$action/$id"))

    private fun relay(context: Context, uri: String?, mutable: Boolean): PendingIntent {
        val intent = Intent(context, RelayActivity::class.java)
            .setData(uri?.let(Uri::parse))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val kind = if (mutable) PendingIntent.FLAG_MUTABLE else PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getActivity(
            context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or kind
        )
    }
}
