import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import matshell.m3e
import matshell.services

PanelWindow {
    id: root
    
    property NotificationService service: null

    anchors { top: true; right: true }
	margins { top: 8; right: 8 }
	color: "transparent"
	focusable: false
	exclusiveZone: 0
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "matshell_notifications"

	implicitWidth: 360
	implicitHeight: column.implicitHeight
	visible: root.service !== null && repeater.count > 0

    Column {
		id: column
		width: parent.width
		spacing: 8

		Repeater {
			id: repeater
			model: root.service ? root.service.popups : []

			delegate: Item {
				id: slot
				width: column.width
				implicitHeight: card.implicitHeight

				readonly property var n: model.n
				readonly property bool expired: true

				readonly property int timeout: {
					if (!slot.n)
						return 0
					if (slot.n.expireTimeout === 0)
						return 0
					if (slot.n.expireTimeout < 0)
						return 5000
					return slot.n.expireTimeout
				}

				NotificationCard {
					id: card
					anchors { top: parent.top; left: parent.left; right: parent.right }
					notification: slot.n
                    opacity: 0
                    transform: Translate { id: slide }

					Component.onCompleted: enterAnim.start()
				}

				ParallelAnimation {
					id: enterAnim
					NumberAnimation {
						target: slide; property: "x"
						from: root.width; to: 0
						duration: M3ETheme.motion.medium1
						easing.type: M3ETheme.motion.emphasized
					}
					NumberAnimation {
						target: card; property: "opacity"
						from: 0; to: 1; duration: 140
					}
				}

				HoverHandler { id: hover }

				ParallelAnimation {
					id: exitAnim
					NumberAnimation {
						target: slide; property: "x"
						to: root.width
						duration: 180
						easing.type: Easing.InCubic
					}
					NumberAnimation {
						target: card; property: "opacity"
						to: 0; duration: 140
					}
					onFinished: slot.expired
						? root.service.removePopup(slot.n, true)
						: root.service.dropPopup(slot.n)
				}

				Timer {
					interval: slot.timeout > 0 ? slot.timeout : 1
					running: slot.timeout > 0 && !hover.hovered &&
						slot.n.urgency !== NotificationUrgency.Critical
					onTriggered: {
						slot.expired = true;
						exitAnim.start();
					}
				}

				Connections {
					target: slot.n
					function onClosed() {
						slot.expired = false;
						exitAnim.start();
					}
				}
			}
		}
	}
}