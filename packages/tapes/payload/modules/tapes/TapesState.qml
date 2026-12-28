pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.theme
import qs.config
import "tape.js" as Tape

/**
 * A line to the Tapes player. The player keeps the music and the tapes; this
 * only mirrors them. It starts the player without a window when the tab is
 * first opened, and lets go again when the tab is closed and nothing plays, so
 * the player can quit by itself.
 */
Singleton {
    id: root

    /** The tab is on screen. */
    property bool wanted: false
    readonly property bool connected: socket.connected

    property string folder: ""
    property var tracks: []
    property int index: -1
    property bool playing: false
    property real position: 0
    property real seconds: 0
    property real volume: 0.8
    property bool repeat: false
    /** When `position` was last told to us. */
    property real stamp: 0
    /** The player could not be started. */
    property bool missing: false

    /** A new folder arrived. */
    signal stocked
    /** The first status after connecting, or any later one. */
    signal reported
    signal problem(string text)

    function send(command) {
        if (!socket.connected)
            return;
        socket.write(JSON.stringify(command) + "\n");
        socket.flush();
    }

    function now() {
        const p = position + (playing ? (Date.now() - stamp) / 1000 : 0);
        return seconds > 0 ? Math.min(seconds, p) : p;
    }

    function _settle() {
        if (wanted) {
            if (!socket.connected && !retry.running) {
                missing = false;
                retry.tries = 0;
                socket.connected = true;
                retry.start();
            }
        } else if (!playing) {
            retry.stop();
            socket.connected = false;
        }
    }
    onWantedChanged: _settle()
    onPlayingChanged: if (!wanted) Qt.callLater(_settle)

    Timer {
        id: retry
        property int tries: 0
        interval: 250
        repeat: true
        onTriggered: {
            if (socket.connected) {
                stop();
                return;
            }
            if (tries === 0)
                Quickshell.execDetached(["sh", "-c", 'PATH="$PATH:$HOME/.local/bin" exec tapes --background']);
            if (++tries > 40) {
                root.missing = true;
                stop();
                return;
            }
            socket.connected = false;
            socket.connected = true;
        }
    }

    Socket {
        id: socket
        path: Quickshell.env("TAPES_SOCKET") || Quickshell.env("XDG_RUNTIME_DIR") + "/tapes.sock"
        connected: false
        parser: SplitParser {
            onRead: data => root._read(data)
        }
        onConnectionStateChanged: {
            if (connected)
                return;
            root.playing = false;
            root.index = -1;
            // The player was closed under us: start it again if the tab is open.
            if (root.wanted && !retry.running)
                Qt.callLater(root._settle);
        }
        onError: error => {}
    }

    function _read(line) {
        let e;
        try {
            e = JSON.parse(line);
        } catch (x) {
            return;
        }
        if (e.type === "crate") {
            folder = e.folder;
            index = -1;
            playing = false;
            position = 0;
            tracks = e.tracks;
            stocked();
        } else if (e.type === "label") {
            if (e.index < tracks.length) {
                tracks[e.index] = e.track;
                labels.restart();
            }
        } else if (e.type === "status") {
            position = e.position;
            stamp = Date.now();
            seconds = e.seconds ?? 0;
            volume = e.volume;
            repeat = e.repeat;
            index = e.index ?? -1;
            playing = e.playing;
            reported();
        } else if (e.type === "problem") {
            problem(e.text);
        }
    }

    // Labels arrive one by one; show them in batches.
    Timer {
        id: labels
        interval: 120
        onTriggered: root.tracks = root.tracks.slice()
    }

    // --- Colours, from the theme ---
    readonly property bool dark: Colors.background.hslLightness < Colors.overBackground.hslLightness
    readonly property color label: dark ? Colors.overBackground : Colors.background
    readonly property color ink: dark ? Colors.adapter.background : Colors.overBackground

    // The theme's surface styles come first: they hold the accents a user has set.
    readonly property var shells: ["primary", "secondary", "tertiary", "error", "tertiaryfocus"].map(v => {
        const style = Styling.getStyledRectConfig(v);
        return [Config.resolveColor(style?.gradient?.[0]?.[0] ?? v), Styling.srItem(v)];
    }).concat([[Colors.blue, Colors.overBlue]]).map(c => ({ shell: Qt.color(c[0]), print: readable(Qt.color(c[0]), Qt.color(c[1])) }))

    function contrast(a, b) {
        const light = c => {
            const f = x => x <= 0.04045 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4);
            return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b) + 0.05;
        };
        const x = light(a), y = light(b);
        return x > y ? x / y : y / x;
    }
    /** The theme's own text colour, unless it can't be read. */
    function readable(on, want) {
        if (contrast(on, want) >= 3)
            return want;
        return contrast(on, ink) > contrast(on, label) ? ink : label;
    }

    function paint(path) {
        const c = shells[Tape.shell(path)];
        return {
            shell: String(c.shell),
            print: String(c.print),
            label: String(label),
            ink: String(ink),
            side: String(Colors.outlineVariant)
        };
    }
}
