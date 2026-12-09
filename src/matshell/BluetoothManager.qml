import QtQuick
import Quickshell
import Quickshell.Bluetooth

QtObject {
    id: root

    property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null;
    readonly property bool enabled: adapter ? adapter.enabled : false;
    readonly property bool discovering: adapter ? adapter.discovering : false
    readonly property var devices: adapter ? adapter.devices.values : []

    readonly property string connectedName: {
        for (var i = 0; i < devices.length; i++) {
            var d = devices[i];
            if (d.connected)
                return d.name || d.deviceName || d.address || "";
        }
        return "";
    }

    function setEnabled(v) {
        if (adapter) adapter.enabled = v;
    }

    function setDiscovering(v) {
        if (adapter) adapter.discovering = v;
    }

    function pairConnectTrust(device) {
        device.pair();
        device.trusted = true;
        device.connect();
    }

    function getIcon(name) {
        const icons = {
            "audio-card": "speaker",
            "audio-input-microphone": "mic",
            "audio-headphones": "headphones",
            "audio-headset": "headphones",
            "camera-photo": "photo_camera",
            "computer": "computer",
            "input-keyboard": "keyboard",
            "input-mouse": "mouse",
            "phone": "smartphone"
        };
        return icons[name] || "bluetooth";
    }
}