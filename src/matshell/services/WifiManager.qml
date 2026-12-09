import QtQuick
import Quickshell
import Quickshell.Networking

QtObject {
    id: root

    property Timer scanTimer: Timer {
        interval: 15000
        repeat: false
        onTriggered: root.setScanning(false)
    }

    readonly property var device: {
        for (var i = 0; i < Networking.devices.values.length; i++) {
            var d = Networking.devices.values[i];
            if (d.type === DeviceType.Wifi)
                return d;
        }
        return null;
    }

    readonly property bool available: device !== null
    readonly property bool enabled: Networking.wifiEnabled
    readonly property bool scanning: device ? device.scannerEnabled : false

    readonly property string connectedName: {
        for (var i = 0; i < networks.length; i++) {
            if (networks[i].connected)
                return networks[i].name;
        }
        return "";
    }

    readonly property var networks: {
        var list = device ? device.networks.values.slice() : [];
        list.sort(function(a, b) {
            return (b.connected - a.connected) ||
                (b.known - a.known) ||
                (b.signalStrength - a.signalStrength);
        });
        return list;
    }

    readonly property var currentNetwork: {
        for (var i = 0; i < networks.length; i++) {
        if (networks[i].connected)
            return networks[i];
        }
        return null;
    }

    readonly property string currentNetworkName:
        currentNetwork ? currentNetwork.name : ""

    function setEnabled(v) {
        Networking.wifiEnabled = v;
    }

    function setScanning(v) {
        if (!device)
            return;

        device.scannerEnabled = v;
        if (v)
            scanTimer.restart();
        else
            scanTimer.stop();
    }

    function getIcon(network) {
        if (!network)
            return "wifi";

        if (network.signalStrength > 0.75)
            return "wifi";
        if (network.signalStrength > 0.5)
            return "wifi_2_bar";
        if (network.signalStrength > 0.25)
            return "wifi_1_bar";
        return "signal_wifi_0_bar";
    }

    // todo: handle connections, atleast delegate via nm?
}
