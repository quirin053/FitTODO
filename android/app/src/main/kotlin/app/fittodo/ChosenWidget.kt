package app.fittodo

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import androidx.core.widget.RemoteViewsCompat
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

/**
 * Shows what somebody chose for it in WidgetSetup. widgets.dart stores the
 * content of every choice.
 */
abstract class ChosenWidget(private val kind: String) : HomeWidgetProvider() {
    /** Null until something was chosen. */
    protected open fun choice(data: SharedPreferences, id: Int): String? =
        data.getString("widget.$id", null)

    protected abstract fun draw(
        context: Context, id: Int, choice: String, content: JSONObject,
    ): RemoteViews

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val choice = choice(widgetData, id)
            val content = widgetData.getString("data.$kind.$choice", null)?.let(::JSONObject)
            val views = when {
                choice == null || content == null -> hint(context, "Wird geladen …")
                content.optBoolean("gone") -> hint(context, "Gibt es nicht mehr")
                else -> draw(context, id, choice, content)
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        val edit = HomeWidgetPlugin.getData(context).edit()
        for (id in ids) edit.remove("widget.$id")
        edit.apply()
    }

    private fun hint(context: Context, text: String) =
        RemoteViews(context.packageName, R.layout.widget_hint).apply {
            setTextViewText(R.id.text, text)
            setOnClickPendingIntent(R.id.text, relay(context, "today"))
        }

    companion object {
        /** What RelayActivity should do, such as "task/id". */
        fun address(context: Context, target: String?): Intent =
            Intent(context, RelayActivity::class.java)
                .setData(target?.let { Uri.parse("fittodo://$it") })
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

        /** Without a [target] every row adds its own. */
        fun relay(context: Context, target: String?): PendingIntent {
            val kind =
                if (target == null) PendingIntent.FLAG_MUTABLE else PendingIntent.FLAG_IMMUTABLE
            return PendingIntent.getActivity(
                context, 0, address(context, target), PendingIntent.FLAG_UPDATE_CURRENT or kind
            )
        }
    }
}

/** Tasks of a list or view and a button for a new one. */
open class ListWidget : ChosenWidget("view") {
    override fun draw(
        context: Context, id: Int, choice: String, content: JSONObject,
    ): RemoteViews {
        val tasks = content.getJSONArray("tasks")
        val items = RemoteViewsCompat.RemoteCollectionItems.Builder()
        for (i in 0 until tasks.length()) {
            val task = tasks.getJSONObject(i)
            val row = RemoteViews(context.packageName, R.layout.widget_row)
            row.setTextViewText(R.id.title, task.getString("title"))
            row.setInt(R.id.urgency, "setColorFilter", task.getLong("color").toInt())
            val own = task.getString("id")
            row.setOnClickFillInIntent(R.id.check, fill("done/$own"))
            row.setOnClickFillInIntent(R.id.title, fill("task/$own"))
            items.addItem(i.toLong(), row)
        }
        val today = choice == "today"
        val views = RemoteViews(context.packageName, R.layout.widget)
        val title = "${content.getString("title")} · ${content.getInt("count")}"
        views.setTextViewText(R.id.header, title)
        views.setOnClickPendingIntent(
            R.id.header, relay(context, if (today) "today" else "view/$choice")
        )
        views.setOnClickPendingIntent(
            R.id.add, relay(context, if (today) "add" else "into/$choice")
        )
        // Rows fill in their own address.
        views.setPendingIntentTemplate(R.id.list, relay(context, null))
        views.setEmptyView(R.id.list, R.id.empty)
        RemoteViewsCompat.setRemoteAdapter(context, views, id, R.id.list, items.build())
        return views
    }

    private fun fill(target: String) = Intent().setData(Uri.parse("fittodo://$target"))
}

/** The same for "Heute", without a choice. */
class TodayWidget : ListWidget() {
    override fun choice(data: SharedPreferences, id: Int) = "today"
}

/** How far the present period of a goal is. */
class GoalWidget : ChosenWidget("goal") {
    override fun draw(
        context: Context, id: Int, choice: String, content: JSONObject,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_goal)
        val exceeded = content.getString("state") == "exceeded"
        val mark = when (content.getString("state")) {
            "met" -> "✓ "
            "exceeded" -> "! "
            else -> ""
        }
        views.setTextViewText(R.id.header, mark + content.getString("title"))
        views.setTextViewText(R.id.text, content.getString("text"))
        views.setTextViewText(R.id.streak, content.getString("streak"))
        // Bars cannot change their color, so there are two.
        for ((bar, shown) in listOf(R.id.bar to !exceeded, R.id.bar_exceeded to exceeded)) {
            views.setProgressBar(bar, 100, content.getInt("percent"), false)
            views.setViewVisibility(bar, if (shown) View.VISIBLE else View.GONE)
        }
        val activity = content.getString("activity")
        views.setOnClickPendingIntent(
            android.R.id.background, relay(context, "activity/$activity")
        )
        return views
    }
}

/** Starts, pauses and saves an activity, or counts one step. */
class ActivityWidget : ChosenWidget("activity") {
    override fun draw(
        context: Context, id: Int, choice: String, content: JSONObject,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_activity)
        views.setTextViewText(R.id.header, content.getString("title"))
        val text = content.getString("text")
        views.setTextViewText(R.id.text, text)
        views.setViewVisibility(R.id.text, if (text.isEmpty()) View.GONE else View.VISIBLE)

        val running = content.has("clock")
        views.setViewVisibility(R.id.clock, if (running) View.VISIBLE else View.GONE)
        // Counts on its own, from or down to that moment.
        val since = System.currentTimeMillis() - content.optLong("clock")
        views.setChronometerCountDown(R.id.clock, content.optBoolean("down"))
        views.setChronometer(R.id.clock, SystemClock.elapsedRealtime() - since, null, running)

        val step = content.optString("step")
        val (icon, label, target) = when (content.optString("button")) {
            "start" -> Triple(R.drawable.widget_start, "Starten", "toggle/$choice")
            "pause" -> Triple(R.drawable.widget_pause, "Pause", "toggle/$choice")
            "count" -> Triple(0, step, "count/$choice")
            else -> Triple(R.drawable.widget_add, "Tracken", "track/$choice")
        }
        views.setViewVisibility(R.id.step, if (icon == 0) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.button, if (icon == 0) View.GONE else View.VISIBLE)
        views.setTextViewText(R.id.step, step)
        if (icon != 0) views.setImageViewResource(R.id.button, icon)
        views.setContentDescription(R.id.button, label)
        views.setOnClickPendingIntent(R.id.button, relay(context, target))
        views.setOnClickPendingIntent(R.id.step, relay(context, target))

        val session = content.optString("session")
        views.setViewVisibility(R.id.save, if (session.isEmpty()) View.GONE else View.VISIBLE)
        views.setOnClickPendingIntent(R.id.save, relay(context, "save/$session"))
        views.setOnClickPendingIntent(
            android.R.id.background, relay(context, "track/$choice")
        )
        return views
    }
}
