import Quickshell
import QtQuick
import QtQuick.Layouts
import m3e

PanelWindow {
    id: root
    property bool opened: false
    anchors { top: parent.top; right: parent.right }

    ListModel {
        id: connectionModel
        ListElement { name: "FBI Surveillance Van"; icon: "wifi"; status: "Connected" }
        ListElement { name: "Quasi"; icon: "wifi"; status: "" }
        ListElement { name: "Ami's Redmi K40"; icon: "wifi_tethering"; status: "" }
    }
    visible: opened
    implicitWidth: 600
    implicitHeight: 200
    color: "transparent"

    M3ESurface {
		id: shade

		anchors.top: parent.top
		anchors.topMargin: 4
		anchors.right: parent.right
		anchors.rightMargin: 16
		width: Math.min(400, parent.width - 32)
		height: Math.min(parent.height - 64, 395)
		radius: M3ETheme.shapes.extraLarge
		color: M3ETheme.colors.surfaceContainerLow
		elevation: 3
		clipContent: true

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

                    M3EText {
                        text: "Wi-Fi"
                        role: "titleLarge"
                        Layout.fillWidth: true
                    }

                    M3ESwitch {
                        id: wifiSwitch
                        checked: true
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
                    model: connectionModel

                    delegate: M3EButtonBase {
                        id: entry
                        width: parent.width
                        implicitHeight: model.status !== "" ? 64 : 56
                        readonly property bool connected:
                            model.status === "Connected"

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
                                name: model.icon
                                size: 24
                                color: entry.connected ?
                                    M3ETheme.colors.onPrimaryContainer :
                                    M3ETheme.colors.onSurfaceVariant
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                M3EText {
                                    text: model.name
                                    role: "labelLarge"
                                    color: entry.connected ?
                                        M3ETheme.colors.onPrimaryContainer :
                                        M3ETheme.colors.onSurface
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }

                                M3EText {
                                    text: model.status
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

                M3EButtonBase {
                    width: parent.width
                    implicitHeight: 40

                    M3EIcon {
                        name: "chevron_right"
                        size: 24
                        color: M3ETheme.colors.onSurfaceVariant
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
    }
}