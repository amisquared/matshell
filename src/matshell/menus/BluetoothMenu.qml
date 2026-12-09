import QtQuick
import QtQuick.Layouts
import matshell.m3e
import matshell.services

Item {
    id: root
    property BluetoothManager manager
    property bool opened: false
    signal backRequested()

    opacity: opened ? 1 : 0
    visible: opacity > 0
    enabled: opened

    transform: Translate {
        x: opened ? 0 : 24

        Behavior on x {
            NumberAnimation {
                duration: M3ETheme.motion.medium1
                easing.type: M3ETheme.motion.emphasized
            }
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: M3ETheme.motion.medium1
            easing.type: M3ETheme.motion.emphasized
        }
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: 16
        contentWidth: width
        contentHeight: contentColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: contentColumn
            width: parent.width
            spacing: 12

            RowLayout {
                width: parent.width
                spacing: 8

                M3EIconButton {
                    icon: "arrow_back"
                    size: "small"
                    onClicked: root.backRequested()
                }

                M3EText {
                    text: "Bluetooth"
                    role: "titleLarge"
                    Layout.fillWidth: true
                }

                M3ESwitch {
                    id: bluetoothSwitch
                    checked: root.manager ? root.manager.enabled : false
                    onToggled: {
                        if (root.manager)
                            root.manager.setEnabled(checked);
                    }
                }
            }

            M3EDivider {
                color: M3ETheme.colors.outlineVariant
                anchors.horizontalCenter: parent.horizontalCenter
                width: 80
                thickness: 2
                radius: 8
            }

            Repeater {
                model: root.manager ? root.manager.devices : []

                delegate: M3EButtonBase {
                    id: entry
                    width: parent.width
                    readonly property var device: modelData
                    readonly property bool connected:
                        device ? device.connected : false
                    implicitHeight: entry.connected ? 64 : 56
                    visible: root.manager.enabled ? root.manager.enabled : false

                    onClicked: {
                        if (!entry.device)
                            return;
                        if (entry.device.connected)
                            entry.device.disconnect();
                        else
                            entry.device.connect();
                    }

                    M3ESurface {
                        anchors.fill: parent
                        radius: M3ETheme.shapes.medium
                        color: entry.connected ?
                            M3ETheme.colors.primaryContainer :
                            "transparent"
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        M3EIcon {
                            name: (root.manager && entry.device) ?
                                root.manager.getIcon(entry.device.icon) :
                                "bluetooth"
                            size: 24
                            color: entry.connected ?
                                M3ETheme.colors.onPrimaryContainer :
                                M3ETheme.colors.onSurfaceVariant
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            M3EText {
                                text: entry.device ?
                                    (entry.device.name ||
                                        entry.device.deviceName ||
                                        entry.device.address) :
                                    ""
                                role: "labelLarge"
                                color: entry.connected ?
                                    M3ETheme.colors.onPrimaryContainer :
                                    M3ETheme.colors.onSurface
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            M3EText {
                                text: entry.connected ? "Connected" :
                                    (entry.device && entry.device.paired ?
                                        "Paired" : "")
                                role: "bodySmall"
                                color: entry.connected ?
                                    M3ETheme.colors.onPrimaryContainer :
                                    M3ETheme.colors.onSurfaceVariant
                                visible: text !== ""
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }
    }
}
