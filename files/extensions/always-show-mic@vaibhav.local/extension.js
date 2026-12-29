import GLib from 'gi://GLib';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

// GNOME's own mic slider hides itself unless an app is recording. This keeps
// the slider visible whenever a mic exists, while the mic icon in the panel
// still only appears during recording, so it stays useful as a privacy hint.
export default class AlwaysShowMicExtension extends Extension {
    enable() {
        if (this._patch())
            return;

        // Quick settings are built asynchronously while the shell starts.
        this._waitId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 200, () => {
            if (!this._patch())
                return GLib.SOURCE_CONTINUE;
            this._waitId = 0;
            return GLib.SOURCE_REMOVE;
        });
    }

    _patch() {
        const volumeInput = Main.panel.statusArea.quickSettings?._volumeInput;
        const slider = volumeInput?._input;
        if (!slider)
            return false;

        const indicator = volumeInput._indicator;
        const originalSync = slider._sync;

        slider._shouldBeVisible = function () {
            return this._stream != null;
        };
        slider._sync = function () {
            originalSync.call(this);
            // The shell hides the device menu arrow when there is only one mic.
            this.menuEnabled = this._deviceItems.size > 0;
            // The shell ties the panel icon to the slider's visibility.
            indicator.visible = this._stream != null && !!this._showInput;
        };

        this._slider = slider;
        slider._sync();
        return true;
    }

    disable() {
        if (this._waitId)
            GLib.source_remove(this._waitId);
        this._waitId = 0;

        if (this._slider) {
            // Drop the overrides, which uncovers the shell's own methods.
            delete this._slider._shouldBeVisible;
            delete this._slider._sync;
            this._slider._sync();
        }
        this._slider = null;
    }
}
