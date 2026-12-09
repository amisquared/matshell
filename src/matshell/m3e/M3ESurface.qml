import QtQuick
import QtQuick.Effects

Item {
	id: root

	property color color: M3ETheme.colors.surfaceContainer
	property real radius: M3ETheme.shapes.medium
	property real topLeftRadius: -1
	property real topRightRadius: -1
	property real bottomLeftRadius: -1
	property real bottomRightRadius: -1
	property int elevation: 0
	property color borderColor: "transparent"
	property real borderWidth: root.borderColor.a > 0 ? 1 : 0
	property bool clipContent: false
	property bool shadowEnabled: root.elevation > 0
	readonly property var elevationLayer:
		M3ETheme.elevation.layer(root.elevation)

	default property alias content: contentItem.data

	Rectangle {
		id: background
		anchors.fill: parent
		color: root.color
		radius: root.radius
		topLeftRadius: root.topLeftRadius >= 0 ?
			root.topLeftRadius : root.radius
		topRightRadius: root.topRightRadius >= 0 ?
			root.topRightRadius : root.radius
		bottomLeftRadius: root.bottomLeftRadius >= 0 ?
			root.bottomLeftRadius : root.radius
		bottomRightRadius: root.bottomRightRadius >= 0 ?
			root.bottomRightRadius : root.radius
		border.color: root.borderColor
		border.width: root.borderWidth
		clip: root.clipContent

		Behavior on color {
			ColorAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}

		Item {
			id: contentItem
			anchors.fill: parent
		}
	}

	RectangularShadow {
		anchors.fill: background
		z: -1
		visible: root.shadowEnabled
		radius: background.radius
		topLeftRadius: background.topLeftRadius
		topRightRadius: background.topRightRadius
		bottomLeftRadius: background.bottomLeftRadius
		bottomRightRadius: background.bottomRightRadius
		blur: root.elevationLayer.blur
		spread: root.elevationLayer.spread
		offset: Qt.vector2d(0, root.elevationLayer.y)
		color: M3ETheme.elevation.color(root.elevation)
		cached: true
	}
}
