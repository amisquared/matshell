import QtQuick
import QtQuick.Layouts
import matshell.m3e
import matshell.services

Item {
    id: root
    property WifiManager manager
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
                    text: "Wi-Fi"
                    role: "titleLarge"
                    Layout.fillWidth: true
                }

                M3ESwitch {
                    id: wifiSwitch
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
                model: root.manager ? root.manager.networks : []

                delegate: M3EButtonBase {
                    id: entry
                    width: parent.width
                    readonly property var network: modelData
                    readonly property bool connected:
                        network ? network.connected : false
                    implicitHeight: entry.connected ? 64 :
                        (network && network.known ? 56 : 48)
                    visible: root.manager.enabled ? root.manager.enabled : false

                    onClicked: {
                        if (!entry.network)
                            return;
                        if (entry.network.connected)
                            entry.network.disconnect();
                        else
                            entry.network.connect();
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

                        Item {
                            implicitHeight: 32
                            implicitWidth: 32
                            M3EIcon {
                                anchors.centerIn: parent
                                size: 24
                                name: root.manager &&
                                    root.manager.currentNetwork ?
                                    root.manager.getIcon(
                                        root.manager.currentNetwork) :
                                    "wifi"
                            }
                            M3EIcon {
                                anchors.centerIn: parent
                                name: "wifi"
                                size: 24
                                color: M3ETheme.colors.onSurfaceVariant
                                opacity: 0.25
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            M3EText {
                                text: entry.network ? entry.network.name : ""
                                role: "labelLarge"
                                color: entry.connected ?
                                    M3ETheme.colors.onPrimaryContainer :
                                    M3ETheme.colors.onSurface
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            M3EText {
                                text: entry.connected ? "Connected" : 
                                    (entry.network && entry.network.known ? "Saved" : "")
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
