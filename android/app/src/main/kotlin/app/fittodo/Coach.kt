package app.fittodo

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Locale
import org.json.JSONObject

/**
 * Called by coach.dart after it stored new cues. A receiver, because Dart can
 * reach one through home_widget even while the app is closed.
 */
class CoachReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Coach.running?.let { return it.load() }
        if (Coach.stored(context).getJSONArray("cues").length() == 0) return
        try {
            context.startForegroundService(Intent(context, Coach::class.java))
        } catch (_: IllegalStateException) {
            // Android does not allow it in the background unless the user has
            // just done something. The next tap in the app catches up.
        }
    }
}

/**
 * Speaks, beeps and moves the notification of a session on at the moments
 * coach.dart has planned. Holds the processor awake, so it is exact while the
 * phone is locked, and ends after the last cue.
 */
class Coach : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val notifications by lazy { getSystemService(NotificationManager::class.java) }
    private val audio by lazy { getSystemService(AudioManager::class.java) }
    private val tones by lazy { ToneGenerator(AudioManager.STREAM_MUSIC, 90) }
    private lateinit var awake: PowerManager.WakeLock
    private lateinit var voice: TextToSpeech

    /** Null until the voice is ready, false without one. */
    private var speaks: Boolean? = null

    /** What came before that. */
    private var early: String? = null

    private var note = 1

    /** Time of the latest cue, none is played twice. */
    private var last = 0L

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        running = this
        awake = getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "fittodo:coach")
            .apply { acquire(12 * 3600_000L) }
        // Not among the cues, which are taken back with every new plan.
        val main = Handler(Looper.getMainLooper())
        voice = TextToSpeech(this) { status -> main.post { ready(status) } }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        note = stored(this).optInt("note", note)
        foreground()
        load()
        return START_STICKY
    }

    override fun onDestroy() {
        if (running == this) running = null
        handler.removeCallbacksAndMessages(null)
        voice.shutdown()
        tones.release()
        awake.release()
    }

    fun load() {
        val data = stored(this)
        handler.removeCallbacksAndMessages(null)
        if (data.has("note")) {
            if (data.getInt("note") != note) {
                stopForeground(STOP_FOREGROUND_DETACH)
                note = data.getInt("note")
                foreground()
            }
        } else {
            // Nobody else can take away the notification of a service.
            stopForeground(STOP_FOREGROUND_REMOVE)
            notifications.cancel(note)
        }
        val now = System.currentTimeMillis()
        val cues = data.getJSONArray("cues")
        for (i in 0 until cues.length()) {
            val cue = cues.getJSONObject(i)
            val at = cue.getLong("at")
            if (at <= last || at < now - 1500) continue
            handler.postDelayed({ play(at, cue) }, maxOf(0, at - now))
        }
        // Runs once nothing is left before it.
        val end = (0 until cues.length()).maxOfOrNull { cues.getJSONObject(it).getLong("at") }
        handler.postDelayed(::endIfQuiet, maxOf(0, (end ?: 0) - now) + 500)
    }

    private fun endIfQuiet() {
        if (early != null || speaks == true && voice.isSpeaking) {
            handler.postDelayed(::endIfQuiet, 500)
            return
        }
        running = null
        stopForeground(STOP_FOREGROUND_DETACH)
        stopSelf()
    }

    private fun play(at: Long, cue: JSONObject) {
        last = maxOf(last, at)
        if (cue.has("title")) show(cue)
        if (cue.has("run")) RelayActivity.work(this, cue.getString("run"))
        if (cue.has("say")) say(cue.getString("say"))
        when (cue.optString("tone")) {
            "short" -> tones.startTone(ToneGenerator.TONE_PROP_BEEP, 120)
            "long" -> tones.startTone(ToneGenerator.TONE_PROP_BEEP, 500)
        }
    }

    private fun say(text: String) {
        when (speaks) {
            null -> early = text
            false -> tones.startTone(ToneGenerator.TONE_PROP_BEEP, 500)
            true -> {
                audio.requestAudioFocus(focus)
                voice.speak(text, TextToSpeech.QUEUE_FLUSH, null, text)
            }
        }
    }

    private fun ready(status: Int) {
        speaks = status == TextToSpeech.SUCCESS
        if (speaks == true) {
            voice.language = Locale.GERMAN
            voice.setAudioAttributes(sound)
            voice.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(id: String?) = Unit
                override fun onDone(id: String?) = quiet()
                @Deprecated("Deprecated in Java")
                override fun onError(id: String?) = quiet()
                private fun quiet() {
                    audio.abandonAudioFocusRequest(focus)
                }
            })
        }
        early?.let(::say)
        early = null
    }

    private fun show(cue: JSONObject) {
        getSystemService(Vibrator::class.java)
            .vibrate(VibrationEffect.createOneShot(300, VibrationEffect.DEFAULT_AMPLITUDE))
        val old = posted() ?: return
        notifications.notify(
            note,
            Notification.Builder.recoverBuilder(this, old)
                .setContentTitle(cue.getString("title"))
                .setContentText(cue.getString("text"))
                .setShowWhen(true)
                .setUsesChronometer(true)
                .setChronometerCountDown(cue.getBoolean("down"))
                .setWhen(cue.getLong("when"))
                .build(),
        )
    }

    private fun posted(): Notification? =
        notifications.activeNotifications.find { it.id == note }?.notification

    /** Takes over what the app shows for the session. */
    private fun foreground() {
        val shown = posted() ?: run {
            notifications.createNotificationChannel(
                NotificationChannel(CHANNEL, "Laufende Sitzung", NotificationManager.IMPORTANCE_LOW),
            )
            Notification.Builder(this, CHANNEL)
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle("Training")
                .build()
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(note, shown, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
        } else {
            startForeground(note, shown)
        }
    }

    companion object {
        /** The one of notifications.dart. */
        private const val CHANNEL = "running"

        private val sound = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_NAVIGATION_GUIDANCE)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()

        /** Music gets quieter for as long as somebody speaks. */
        private val focus =
            AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                .setAudioAttributes(sound)
                .build()

        var running: Coach? = null
            private set

        fun stored(context: Context) = JSONObject(
            HomeWidgetPlugin.getData(context).getString("coach", null) ?: """{"cues":[]}""",
        )
    }
}
