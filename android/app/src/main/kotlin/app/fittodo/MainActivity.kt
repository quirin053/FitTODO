package app.fittodo

import android.view.KeyEvent
import android.view.View
import io.flutter.embedding.android.FlutterFragment
import io.flutter.embedding.android.FlutterFragmentActivity

/** A fragment activity, because Health Connect needs one to ask for access. */
class MainActivity : FlutterFragmentActivity() {
    /**
     * Android sends keys to the view with the focus. The one of Flutter has
     * none until somebody types a text, but the volume keys count in training
     * mode. Those that Flutter does not take come back here and set the volume.
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val volume = event.keyCode == KeyEvent.KEYCODE_VOLUME_UP ||
            event.keyCode == KeyEvent.KEYCODE_VOLUME_DOWN
        val flutter = findViewById<View>(FlutterFragment.FLUTTER_VIEW_ID)
        if (volume && flutter?.hasFocus() == false && flutter.dispatchKeyEvent(event)) return true
        return super.dispatchKeyEvent(event)
    }
}
