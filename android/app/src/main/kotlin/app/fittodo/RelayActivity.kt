package app.fittodo

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.Toast
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.OutOfQuotaPolicy
import androidx.work.WorkManager
import androidx.work.workDataOf
import dev.fluttercommunity.workmanager.BackgroundWorker
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import java.io.File
import org.json.JSONObject

/** Never visible. Passes on shared texts, taps on the widget and NFC tags. */
class RelayActivity : Activity() {
    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        if (intent.action == Intent.ACTION_SEND) share() else intent.data?.let(::tapped)
        finish()
    }

    private fun share() {
        val text = intent.getStringExtra(Intent.EXTRA_TEXT) ?: return
        val inbox = File(filesDir, "inbox").apply { mkdirs() }
        val name = "${System.currentTimeMillis()}.json"
        val content = JSONObject()
            .put("text", text)
            .put("subject", intent.getStringExtra(Intent.EXTRA_SUBJECT))
        // Renamed when complete, Dart may be reading at the same time.
        val temp = File(cacheDir, name).apply { writeText(content.toString()) }
        temp.renameTo(File(inbox, name))
        work(this, "inbox")
        toast("In „Nicht zugeordnet“ abgelegt")
    }

    private fun tapped(uri: Uri) {
        when (uri.host) {
            "done" -> {
                work(this, "done:${uri.lastPathSegment}")
                toast("Erledigt")
            }
            // Buttons of a widget, which shows the result itself.
            "toggle", "count", "save" -> work(this, "${uri.host}:${uri.lastPathSegment}")
            // A template, from an NFC tag.
            "start" -> {
                work(this, "tag:${uri.lastPathSegment}")
                toast("Vorlage ausgelöst")
            }
            else -> startActivity(
                Intent(this, MainActivity::class.java)
                    .setAction(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION)
                    .setData(uri)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
        }
    }

    private fun toast(text: String) =
        Toast.makeText(applicationContext, text, Toast.LENGTH_SHORT).show()

    companion object {
        /** Runs a command of background.dart without showing the app. */
        fun work(context: Context, command: String) {
            val request = OneTimeWorkRequestBuilder<BackgroundWorker>()
                .setInputData(workDataOf(BackgroundWorker.DART_TASK_KEY to command))
                .setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
                .build()
            WorkManager.getInstance(context).enqueue(request)
        }
    }
}
