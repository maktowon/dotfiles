pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick

// Every open app that can play sound, for the per-app mixer:
//  - live:  apps with a PipeWire playback stream right now (volume applies at once)
//  - idle:  apps connected to PipeWire, or exposing an MPRIS player, that aren't
//           playing. Their slider shows WirePlumber's saved volume; a change is
//           kept and applied the moment that app opens a stream again.
// Apps are grouped by program (".Discord-wrapped" / "WEBRTC VoiceEngine" -> Discord).
Singleton {
    id: root

    // Daemons and tools that talk to PipeWire but never play app audio
    readonly property var ignored: ["pipewire", "wireplumber", "quickshell", "hyprland",
        "xdg-desktop-portal", "xdg-desktop-portal-hyprland", "xdg-desktop-portal-gtk",
        "pw-dump", "pw-cli", "pw-cat", "pw-play", "wpctl", "pactl"]

    readonly property var streams: Pipewire.nodes.values
        .filter(n => n.isStream && n.audio && n.isSink)

    // [{ key, names: [application.name…] }] of connected PipeWire clients, polled
    property var clients: []
    // application.name -> { volume, muted } from WirePlumber's restore file
    property var saved: ({})
    // Set while the media panel is open; idle apps are only looked up then
    // (playing apps come straight from PipeWire and need no polling)
    property bool watching: false

    // key -> { volume?, muted? } set on an idle app, waiting for its stream
    property var pending: ({})

    // Live rows first, then idle ones, each sorted by name
    readonly property var apps: {
        const live = streams.map(n => ({ uid: `node:${n.id}`, key: streamKey(n), node: n }))
            .map(a => Object.assign(a, { name: displayName(a.key) }))
            .sort((a, b) => a.name.localeCompare(b.name));
        const liveKeys = new Set(live.map(a => a.key));

        const idle = new Map();
        for (const c of clients) {
            if (!liveKeys.has(c.key)) idle.set(c.key, (idle.get(c.key) ?? []).concat(c.names));
        }
        for (const p of Mpris.players.values) {
            const key = normalize(p.desktopEntry || p.identity);
            if (key && !liveKeys.has(key) && !ignored.includes(key))
                idle.set(key, (idle.get(key) ?? []).concat([p.identity]));
        }

        const rest = [...idle].map(([key, names]) => {
            const s = savedFor(names);
            const p = pending[key] ?? {};
            return {
                uid: `idle:${key}`, key, node: null, name: displayName(key),
                volume: p.volume ?? s.volume, muted: p.muted ?? s.muted
            };
        }).sort((a, b) => a.name.localeCompare(b.name));

        return live.concat(rest);
    }

    // ".Discord-wrapped" -> "discord", "Firefox" -> "firefox"
    function normalize(s) {
        return (s ?? "").replace(/^\./, "").replace(/-wrapped$/, "").replace(/\.desktop$/, "").toLowerCase();
    }

    function streamKey(n) {
        const p = n.properties ?? {};
        const name = p["application.name"] ?? n.name ?? "";
        // ALSA apps (Cider) show up as "PipeWire ALSA [Cider]"
        const alsa = name.match(/^PipeWire ALSA \[(.+)\]$/);
        if (alsa) return normalize(alsa[1]);
        return normalize(p["application.process.binary"] || name);
    }

    function displayName(key) {
        const player = Mpris.players.values.find(p => normalize(p.desktopEntry || p.identity) === key);
        if (player?.identity) return player.identity;
        return key.charAt(0).toUpperCase() + key.slice(1);
    }

    // Saved volume of any of the app's names (ALSA apps are saved under their wrapper name)
    function savedFor(names) {
        for (const n of names) {
            const s = saved[n] ?? saved[`PipeWire ALSA [${n}]`];
            if (s) return s;
        }
        return { volume: 1, muted: false };
    }

    function setVolume(key, v) {
        root.pending = Object.assign({}, pending, { [key]: Object.assign({}, pending[key], { volume: v, muted: false }) });
    }

    function toggleMute(key, muted) {
        root.pending = Object.assign({}, pending, { [key]: Object.assign({}, pending[key], { muted: !muted }) });
    }

    // Stream properties / audio are only live while bound
    PwObjectTracker {
        objects: root.streams
    }

    // Hand pending changes to the app's stream once it is up
    Timer {
        interval: 300
        repeat: true
        running: Object.keys(root.pending).length > 0
        onTriggered: {
            let left = Object.assign({}, root.pending);
            for (const n of root.streams) {
                const p = left[root.streamKey(n)];
                if (!p || !n.ready || !n.audio) continue;
                if (p.volume !== undefined) n.audio.volume = p.volume;
                if (p.muted !== undefined) n.audio.muted = p.muted;
                delete left[root.streamKey(n)];
            }
            if (Object.keys(left).length !== Object.keys(root.pending).length) root.pending = left;
        }
    }

    // Connected clients (Quickshell has no API for these, so ask pw-dump)
    Process {
        id: dump
        command: ["pw-dump"]
        stdout: StdioCollector {
            onStreamFinished: {
                let objs;
                try { objs = JSON.parse(text); } catch (e) { return; }
                const byKey = new Map();
                for (const o of objs) {
                    if (o.type !== "PipeWire:Interface:Client") continue;
                    const p = o.info?.props ?? {};
                    const name = p["application.name"] ?? "";
                    const key = root.normalize(p["application.process.binary"] || name);
                    if (!key || root.ignored.includes(key)) continue;
                    byKey.set(key, (byKey.get(key) ?? []).concat([name]));
                }
                const next = [...byKey].map(([key, names]) => ({ key, names }));
                if (JSON.stringify(next) !== JSON.stringify(root.clients)) root.clients = next;
            }
        }
    }

    // Lines like: Output/Audio:application.name:PipeWire\sALSA\s\oCider\c={"volume":1, "channelVolumes":[…], "mute":false}
    FileView {
        id: state
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/wireplumber/stream-properties"
        onLoaded: {
            const out = {};
            for (const line of text().split("\n")) {
                const m = line.match(/^Output\/Audio:application\.name:(.+?)=(\{.*\})$/);
                if (!m) continue;
                const name = m[1].replace(/\\s/g, " ").replace(/\\o/g, "[").replace(/\\c/g, "]").replace(/\\e/g, "=");
                try {
                    const v = JSON.parse(m[2]);
                    const ch = v.channelVolumes ?? [];
                    // Saved per-channel volumes are raw; sliders use the cubic
                    // (wpctl / pavucontrol) scale, like Quickshell does
                    const raw = ch.length ? ch.reduce((a, b) => a + b, 0) / ch.length : 1;
                    out[name] = {
                        volume: Math.cbrt(raw),
                        muted: v.mute ?? false
                    };
                } catch (e) {}
            }
            root.saved = out;
        }
    }

    Timer {
        interval: 3000
        running: root.watching
        repeat: true
        triggeredOnStart: true
        onTriggered: {
                        if (!dump.running) dump.running = true;
            state.reload();
        }
    }
}
