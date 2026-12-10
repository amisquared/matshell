import QtQuick
import QtQuick.Layouts
import matshell.m3e
import matshell.components
import matshell.services

Item {
    id: root
    property NotificationService service
    property bool opened: false
    signal backRequested()

    readonly property real contentHeight: flickable.contentHeight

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
                    text: "Notifications"
                    role: "titleLarge"
                    Layout.fillWidth: true
                }

                M3EText {
                    text: root.service ?
                        String(root.service.count) : "0"
                    role: "labelLarge"
                    color: M3ETheme.colors.onSurfaceVariant
                }

                M3EIconButton {
                    icon: "delete_sweep"
                    size: "small"
                    tooltip: "Clear all"
                    onClicked: root.service ?
                        root.service.clear() : null
                }
            }

            M3EDivider {
                color: M3ETheme.colors.outlineVariant
                anchors.horizontalCenter: parent.horizontalCenter
                width: 80
                thickness: 2
                radius: 8
            }

            M3EText {
                text: "No notifications"
                role: "bodyMedium"
                color: M3ETheme.colors.onSurfaceVariant
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.service ?
                    root.service.count === 0 : true
            }

            Repeater {
                model: root.service ? root.service.list : []

                delegate: NotificationCard {
                    width: parent.width
                    notification: modelData
                }
            }
        }
    }
}
