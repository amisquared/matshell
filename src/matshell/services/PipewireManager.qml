import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

QtObject {
    id: root

    property int volume: 0
    property bool muted: false
    property bool micMuted: false

    property Process readProcess: Process {
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]

        stdout: StdioCollector {
            onStreamFinished: {
                var match = text.match(/Volume:\s*([0-9.]+)/);
                if (match)
                    root.volume = Math.round(parseFloat(match[1]) * 100);
                root.muted = text.indexOf("[MUTED]") !== -1;
            }
        }
    }

    property Process setProcess: Process {}

    property Process muteProcess: Process {}

    property Timer debounce: Timer {
        interval: 120
        repeat: false
        onTriggered: root.setProcess.exec([
            "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@",
            (root.volume / 100).toFixed(2)
        ])
    }

    property Connections sinkConnection: Connections {
        target: Pipewire

        function onDefaultAudioSinkChanged() {
            root.refresh();
        }
    }

    function refresh() {
        root.readProcess.exec([
            "wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"
        ]);
    }

    function setVolume(value) {
        root.volume = Math.max(0, Math.min(100, Math.round(value)));
        root.debounce.restart();
    }

    function setMicVolume(value) {
        root.setProcess.exec([
            "wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@",
            (Math.max(0, Math.min(100, Math.round(value))) / 100).toFixed(2)
        ]);
    }

    function setMuted(value) {
        root.muted = value;
        root.muteProcess.exec([
            "wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@",
            value ? "1" : "0"
        ]);
    }

    function setMicMuted(value) {
        root.micMuted = value;
        root.muteProcess.exec([
            "wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@",
            value ? "1" : "0"
        ]);
    }

    Component.onCompleted: root.refresh()
}
