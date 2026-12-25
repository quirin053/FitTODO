package app.fittodo

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import android.widget.ArrayAdapter
import android.widget.ListView
import android.widget.Toast
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONObject

/** Asks what a new widget should show, or an old one from now on. */
class WidgetSetup : Activity() {
    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        // Leaving without a choice takes a new widget away again.
        setResult(RESULT_CANCELED)
        val id = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID
        )
        val provider = AppWidgetManager.getInstance(this).getAppWidgetInfo(id)?.provider
        val (kind, title) = when (provider?.className?.substringAfterLast('.')) {
            "ListWidget" -> "view" to "Liste oder Ansicht"
            "GoalWidget" -> "goal" to "Goal"
            "ActivityWidget" -> "activity" to "Activity"
            else -> return finish()
        }
        val data = HomeWidgetPlugin.getData(this)
        val all = JSONObject(data.getString("choices", "{}")!!).optJSONArray(kind)
        if (all == null || all.length() == 0) {
            val text = if (all == null) "Öffne zuerst FitTODO" else "Lege zuerst in FitTODO an: $title"
            Toast.makeText(applicationContext, text, Toast.LENGTH_LONG).show()
            return finish()
        }
        setTitle(title)
        val names = List(all.length()) { all.getJSONArray(it).getString(1) }
        val list = ListView(this)
        list.adapter = ArrayAdapter(this, android.R.layout.simple_list_item_1, names)
        list.setOnItemClickListener { _, _, at, _ ->
            data.edit().putString("widget.$id", all.getJSONArray(at).getString(0)).commit()
            sendBroadcast(
                Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .setComponent(provider)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(id))
            )
            // Only what widgets show is stored for them.
            RelayActivity.work(this, "widget")
            setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id))
            finish()
        }
        setContentView(list)
    }
}
