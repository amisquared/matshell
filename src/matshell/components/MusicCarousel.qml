import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import matshell.m3e

Item {
    id: root
    property var mpris: null

    readonly property MprisPlayer player:
        root.mpris && root.mpris.hasPlayer ? root.mpris.defaultPlayer : null

    implicitHeight: root.player ? 128 : 0
    visible: root.player !== null

    M3ESurface {
        id: card
        anchors.fill: parent
        radius: M3ETheme.radius("large")
        clipContent: true
        color: M3ETheme.colors.surfaceContainerHighest

        ClippingRectangle {
            id: artClip
            anchors.fill: parent
            radius: M3ETheme.radius("large")
            color: "transparent"

            Image {
                id: art
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                source: root.mpris ? root.mpris.artSource : ""
                visible: status === Image.Ready && source !== ""
            }

            Rectangle {
                anchors.fill: parent
                color: "black"
                opacity: 0.4
            }
        }

        RowLayout {
            id: contentRow
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: 16
            anchors.topMargin: 16
            anchors.bottomMargin: 56
            width: parent.width - 32
            spacing: 16

            RowLayout {
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 2

                    Item {
                        id: titleBox
                        property bool held: false
                        Layout.fillWidth: true
                        implicitHeight: title.implicitHeight
                        clip: true

                        M3EText {
                            id: title
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.mpris ? root.mpris.trackTitle : ""
                            role: "titleSmall"
                            weightAxis: 600
                            color: "#ffffff"
                        }

                        Timer {
                            id: marqueeTimer
                            interval: 33
                            repeat: true
                            running: !titleBox.held &&
                                title.implicitWidth > titleBox.width
                            onTriggered: {
                                var nx = title.x - 1
                                if (nx <= -title.implicitWidth)
                                    nx = titleBox.width
                                title.x = nx
                            }
                        }

                        Connections {
                            target: root.mpris
                            function onTrackTitleChanged() {
                                title.x = 0
                                titleBox.held = true
                                releaseTimer.restart()
                            }
                        }

                        Timer {
                            id: releaseTimer
                            interval: 400
                            onTriggered: titleBox.held = false
                        }
                    }

                    M3EText {
                        text: root.mpris ? root.mpris.artist : ""
                        role: "labelMedium"
                        color: "#B3FFFFFF"
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                }
                M3EButtonBase {
                    implicitWidth: 60
                    implicitHeight: 48
                    visible: root.player !== null && root.player.canTogglePlaying
                    onClicked: root.mpris.toggle()

                    onPressStarted: {
                        ripple.color = M3ETheme.colors.onPrimary
                        ripple.burst(pressX, pressY)
                    }

                    M3ESurface {
                        anchors.fill: parent
                        radius: height / 2
                        color: M3ETheme.colors.primary
                    }

                    M3EStateLayer {
                        anchors.fill: parent
                        radius: height / 2
                        color: M3ETheme.colors.onPrimary
                        pressed: pressed
                        hovered: hovered
                        focused: focused && !pressed
                    }

                    M3ERipple {
                        id: ripple
                        anchors.fill: parent
                    }

                    M3EIcon {
                        anchors.centerIn: parent
                        name: root.player && root.player.isPlaying ? "pause" : "play_arrow"
                        size: 24
                        color: M3ETheme.colors.onPrimary
                    }
                }
            }
        }

        RowLayout {
            id: controlRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.bottomMargin: 2
            spacing: 8

            M3EIconButton {
                icon: "skip_previous"
                iconSize: 20
                useCustomColors: true
                contentColor: "#ffffff"
                tooltip: "Previous"
                enabled: root.player ? root.player.canGoPrevious : false
                onClicked: root.mpris.prev()
            }

            M3ESlider {
                id: scrubber
                Layout.fillWidth: true
                from: 0
                to: root.player && root.player.length > 0 ? root.player.length : 1
                trackThickness: 4
                thumbSize: 12
                enabled: root.player ? root.player.canSeek : false

                onValueChanged: {
                    if (!pressed && !dragging)
                        return;
                    if (root.mpris)
                        root.mpris.seek(scrubber.value);
                }
            }

            M3EIconButton {
                icon: "skip_next"
                iconSize: 20
                useCustomColors: true
                contentColor: "#ffffff"
                tooltip: "Next"
                enabled: root.player ? root.player.canGoNext : false
                onClicked: root.mpris.next()
            }
        }
    }

    Connections {
        target: root.player

        function onPositionChanged() {
            if (!scrubber.pressed && !scrubber.dragging)
                scrubber.value = root.player.position;
        }
    }
}
