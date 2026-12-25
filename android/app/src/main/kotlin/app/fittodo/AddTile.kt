package app.fittodo

import android.content.Intent
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/** The tile of the quick settings that opens the field for a new task. */
class AddTile : TileService() {
    override fun onStartListening() {
        qsTile?.apply { state = Tile.STATE_INACTIVE }?.updateTile()
    }

    override fun onClick() = if (isLocked) unlockAndRun(::open) else open()

    @Suppress("DEPRECATION", "StartActivityAndCollapseDeprecated")
    private fun open() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(ChosenWidget.relay(this, "add"))
        } else {
            startActivityAndCollapse(
                ChosenWidget.address(this, "add").addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
        }
    }
}
