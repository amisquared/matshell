import QtQuick
import QtQuick.Layouts
import Quickshell
import matshell.m3e

Item {
	id: root

	property var notification: null

	readonly property bool hasNotification:
		root.notification !== null
	readonly property var n: root.notification

	implicitWidth: 320
	implicitHeight: root.hasNotification ?
		card.implicitHeight : 0

	M3ESurface {
		id: card
		anchors.top: parent.top
		anchors.left: parent.left
		anchors.right: parent.right
		radius: M3ETheme.radius("large")
		color: M3ETheme.colors.surfaceContainerHigh
		implicitHeight: content.implicitHeight + 24

		ColumnLayout {
			id: content
			anchors.fill: parent
			anchors.margins: 12
			spacing: 4

			RowLayout {
				Layout.fillWidth: true
				spacing: 8

				Item {
					Layout.alignment: Qt.AlignTop
					Layout.preferredWidth: 20
					Layout.preferredHeight: 20
					Image {
						anchors.fill: parent
						source: root.n ?
							Quickshell.iconPath(
								root.n.appIcon,
								"application-x-generic") : ""
						asynchronous: true
						fillMode: Image.PreserveAspectFit
					}
					Image {
						visible: root.n ? root.n.image !== "" : false
						source: root.n ? root.n.image : ""
						width: 12
						height: 12
						anchors { right: parent.right; bottom: parent.bottom }
						asynchronous: true
						fillMode: Image.PreserveAspectCrop
					}
				}

				ColumnLayout {
					Layout.fillWidth: true
					Layout.alignment: Qt.AlignTop
					spacing: 0

					M3EText {
						text: root.n ? root.n.appName : ""
						role: "labelSmall"
						color: M3ETheme.colors.onSurfaceVariant
						visible: text !== ""
						Layout.fillWidth: true
						elide: Text.ElideRight
					}

					M3EText {
						text: root.n ? root.n.summary : ""
						role: "titleSmall"
						weightAxis: 600
						Layout.fillWidth: true
						elide: Text.ElideRight
					}
				}

				M3EIconButton {
					icon: "close"
					size: "small"
					Layout.alignment: Qt.AlignTop
					tooltip: "Dismiss"
					onClicked: root.n ? root.n.dismiss() : null
				}
			}

			// Image {
			// 	visible: root.n ? root.n.image !== "" : false
			// 	source: root.n ? root.n.image : ""
			// 	Layout.alignment: Qt.AlignHCenter
			// 	Layout.preferredWidth: 240
			// 	Layout.preferredHeight: 120
			// 	asynchronous: true
			// 	fillMode: Image.PreserveAspectFit
			// 	clip: true
			// }

			M3EText {
				text: root.n ? root.n.body : ""
				role: "bodyMedium"
				color: M3ETheme.colors.onSurfaceVariant
				visible: text !== ""
				textFormat: Text.RichText
				wrapMode: Text.WrapAtWordBoundaryOrAnywhere
				Layout.fillWidth: true
			}

			Flow {
				visible: root.n ? root.n.actions.length > 0 : false
				Layout.fillWidth: true
				Layout.topMargin: 4
				spacing: 8

				Repeater {
					model: root.n ? root.n.actions : []

					delegate: M3EChip {
						text: modelData ? modelData.text : ""
						icon: root.n && root.n.hasActionIcons ?
							modelData.identifier : ""
						variant: "assist"
						onClicked: modelData ? modelData.invoke() : null
					}
				}
			}

			RowLayout {
				visible: root.n ? root.n.hasInlineReply : false
				Layout.fillWidth: true
				Layout.topMargin: 4
				spacing: 8

				M3ETextField {
					id: replyField
					Layout.fillWidth: true
					placeholderText: root.n &&
						root.n.inlineReplyPlaceholder !== "" ?
						root.n.inlineReplyPlaceholder : "Reply"

					function sendReply() {
						if (root.n && replyField.text !== "") {
							root.n.sendInlineReply(replyField.text)
							replyField.text = ""
						}
					}

					onAccepted: replyField.sendReply()
				}

				M3EIconButton {
					icon: "send"
					size: "small"
					tooltip: "Send"
					onClicked: replyField.sendReply()
				}
			}
		}
	}
}
