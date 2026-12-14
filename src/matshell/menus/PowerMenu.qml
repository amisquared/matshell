import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import matshell.m3e
import matshell.services

Item { 
    id: root

    property bool opened: false
    property bool hibernateAvailable: false
    signal backRequested()
    signal closeRequested()

    // Flickable has 16 px margins on both sides; include them so the
    // QuickPanel height matches the viewport and the last row isn't clipped.
    readonly property real contentHeight: flickable.contentHeight + 32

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

    Process {
        id: hibernateCheck
        command: ["busctl", "call", "org.freedesktop.login1",
            "/org/freedesktop/login1", "org.freedesktop.login1.Manager",
            "CanHibernate"]
        stdout: StdioCollector {
            onStreamFinished: 
                root.hibernateAvailable = text.indexOf("\"yes\"") !== -1
        }
    }

    Component.onCompleted: hibernateCheck.running = true

    Process { id: actionProcess }

    function run(action) {
        if (action === "logout")
            actionProcess.exec(["niri", "msg", "action", "quit",
                "--skip-confirmation"]);
        else if (action === "reboot")
            actionProcess.exec(["systemctl", "reboot", "--no-block"]);
        else if (action === "poweroff")
            actionProcess.exec(["systemctl", "poweroff", "--no-block"]);
        else if (action === "hibernate")
            actionProcess.exec(["systemctl", "hibernate", "--no-block"]);
        else
            return;
        root.closeRequested();
    }
    Flickable {
        id: flickable
        anchors.fill: parent
        anchors.margins: 16
        contentWidth: width
        contentHeight: contentColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: contentColumn
            width: parent.width
            spacing: 4

            RowLayout {
                width: parent.width
                spacing: 8

                M3EIconButton {
                    icon: "arrow_back"
                    size: "small"
                    onClicked: root.backRequested()
                }
                M3EText {
                    text: "Power"
                    role: "titleLarge"
                    Layout.fillWidth: true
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
                model: [
                    { action: "logout", label: "Log out", icon: "logout" },
                    { action: "hibernate", label: "Hibernate",
                        icon: "bedtime", needsHibernate: true },
                    { divider: true },
                    { action: "reboot", label: "Restart",
                        icon: "restart_alt" },
                    { action: "poweroff", label: "Power off",
                        icon: "power_settings_new", destructive: true }
                ]

                delegate: Item {
                    id: entry
                    required property var modelData
                    readonly property bool isDivider:
                        entry.modelData.divider === true
                    readonly property bool available:
                        !entry.modelData.needsHibernate ||
                        root.hibernateAvailable

                    width: parent.width
                    height: entry.isDivider ? 9 : 56

                    M3EDivider {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        visible: entry.isDivider
                    }

                    M3EButtonBase {
                        anchors.fill: parent
                        visible: !entry.isDivider
                        enabled: entry.available
                        onClicked: root.run(entry.modelData.action)

                        M3ESurface {
                            anchors.fill: parent
                            radius: M3ETheme.shapes.medium
                            color: parent.pressed || parent.hovered ?
                                M3ETheme.colors.surfaceContainerHigh :
                                "transparent"
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 12

                            Item {
                                implicitWidth: 32
                                implicitHeight: 32
                                M3EIcon {
                                    anchors.centerIn: parent
                                    size: 24
                                    name: entry.modelData.icon || ""
                                    color: entry.modelData.destructive ?
                                        M3ETheme.colors.error :
                                        M3ETheme.colors.onSurfaceVariant
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                M3EText {
                                    text: entry.modelData.label || ""
                                    role: "labelLarge"
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    color: entry.modelData.destructive ?
                                        M3ETheme.colors.error :
                                        M3ETheme.colors.onSurface
                                }
                                M3EText {
                                    text: entry.modelData.needsHibernate &&
                                        !root.hibernateAvailable ?
                                        "Unavailable (no disk swap)" : ""
                                    visible: text !== ""
                                    role: "bodySmall"
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    color: M3ETheme.colors.onSurfaceVariant
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}