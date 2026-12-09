import QtQuick
import Quickshell.Io

QtObject {
    id: root

    property bool available: false
    property int brightness: 0
    property int maxBrightness: 0

    readonly property int percent:
        maxBrightness > 0 ?
        Math.round(brightness * 100 / maxBrightness) : 0

    property Process readMax: Process {
        command: ["brightnessctl", "max"]

        stdout: StdioCollector {
            onStreamFinished: {
                var value = parseInt(text.trim());
                root.maxBrightness = isNaN(value) ? 0 : value;
                root.available = root.maxBrightness > 0;

                if (root.available)
                    root.refresh();
            }
        }

    }

    property Process readBrightness: Process {
        command: ["brightnessctl", "get"]

        stdout: StdioCollector {
            onStreamFinished: {
                var value = parseInt(text.trim());
                if (!isNaN(value))
                    root.brightness = value;
            }
        }
    }

    property Process setBrightness: Process {}

    function probe() {
        root.available = false;
        root.maxBrightness = 0;
        root.readMax.exec(["brightnessctl", "max"]);
    }

    function refresh() {
        if (!root.available)
            return;

        root.readBrightness.exec(["brightnessctl", "get"]);
    }

    function setPercent(value) {
        if (!root.available)
            return;

        var clamped = Math.max(0, Math.min(100, Math.round(value)));
        var raw = Math.round(root.maxBrightness * clamped / 100);

        root.brightness = raw;
        root.setBrightness.exec(["brightnessctl", "set", String(raw)]);
    }

    Component.onCompleted: root.probe()
}
