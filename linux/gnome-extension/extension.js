import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

const OBJECT_PATH = '/com/jmdev/app/DesktopControl';
const ACTIVATION_TIMEOUT_MS = 1000;

// It only answers whether a window was found: the titles of the windows never
// leave the shell.
const WINDOWS_INTERFACE = `
<node>
  <interface name="com.jmdev.app.DesktopControl.Windows">
    <method name="Activate">
      <arg type="s" direction="in" name="class_pattern"/>
      <arg type="s" direction="in" name="title_pattern"/>
      <arg type="s" direction="out" name="result"/>
    </method>
  </interface>
</node>`;

const Result = {
    ACTIVE: 'active',
    NOT_FOUND: 'not-found',
    NOT_ACTIVATED: 'not-activated',
};

class WindowActivator {
    constructor() {
        this._waits = new Set();
        this._object = Gio.DBusExportedObject.wrapJSObject(
            WINDOWS_INTERFACE, this);
        this._object.export(Gio.DBus.session, OBJECT_PATH);
    }

    destroy() {
        this._object.unexport();
        for (const finish of [...this._waits])
            finish(Result.NOT_ACTIVATED);
    }

    async ActivateAsync([classPattern, titlePattern], invocation) {
        try {
            const result = await this._activate(
                new RegExp(classPattern), new RegExp(titlePattern));
            invocation.return_value(new GLib.Variant('(s)', [result]));
        } catch (error) {
            invocation.return_dbus_error(
                'com.jmdev.app.DesktopControl.Error.Failed', error.message);
        }
    }

    _activate(classPattern, titlePattern) {
        const isTarget = window =>
            classPattern.test((window.get_wm_class() ?? '').toLowerCase()) &&
            titlePattern.test(window.get_title() ?? '');

        const focused = global.display.focus_window;
        if (focused && !Main.overview.visible && isTarget(focused))
            return Promise.resolve(Result.ACTIVE);

        // The window used last comes first.
        const windows = global.display
            .get_tab_list(Meta.TabList.NORMAL_ALL, null)
            .filter(isTarget);
        // Floating videos are browser windows too, always above the rest.
        const window = windows.find(each => !each.is_above()) ?? windows[0];
        if (!window)
            return Promise.resolve(Result.NOT_FOUND);
        Main.activateWindow(window);
        return this._waitForFocus(window);
    }

    _waitForFocus(window) {
        if (global.display.focus_window === window)
            return Promise.resolve(Result.ACTIVE);
        return new Promise(resolve => {
            let timeoutId = 0;
            let focusId = 0;
            const finish = result => {
                global.display.disconnect(focusId);
                GLib.source_remove(timeoutId);
                this._waits.delete(finish);
                resolve(result);
            };
            focusId = global.display.connect('notify::focus-window', () => {
                if (global.display.focus_window === window)
                    finish(Result.ACTIVE);
            });
            timeoutId = GLib.timeout_add(
                GLib.PRIORITY_DEFAULT, ACTIVATION_TIMEOUT_MS, () => {
                    finish(Result.NOT_ACTIVATED);
                    return GLib.SOURCE_REMOVE;
                });
            this._waits.add(finish);
        });
    }
}

export default class DesktopControlExtension extends Extension {
    enable() {
        this._activator = new WindowActivator();
    }

    disable() {
        this._activator.destroy();
        this._activator = null;
    }
}
