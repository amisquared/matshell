import QtQuick

M3EButtonBase {
	id: root

	property string text: ""
	property bool indeterminate: false

	checkable: true
	readonly property real boxSize: 18
	readonly property color boxColor: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		if (root.checked || root.indeterminate)
			return M3ETheme.colors.primary;
		return "transparent";
	}
	readonly property color markColor: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		return M3ETheme.colors.onPrimary;
	}
	readonly property color outlineColor: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		if (root.checked || root.indeterminate)
			return M3ETheme.colors.primary;
		return M3ETheme.colors.onSurfaceVariant;
	}

	implicitWidth: checkRow.implicitWidth
	implicitHeight: 48
	Accessible.role: Accessible.CheckBox
	Accessible.name: root.text
	Accessible.checkable: true
	Accessible.checked: root.checked
	Accessible.pressed: root.pressed

	Row {
		id: checkRow
		anchors.left: parent.left
		anchors.verticalCenter: parent.verticalCenter
		spacing: 12

		Item {
			width: 40
			height: 40
			anchors.verticalCenter: parent.verticalCenter

			Rectangle {
				id: box
				anchors.centerIn: parent
				width: root.boxSize
				height: root.boxSize
				radius: 2
				color: root.boxColor
				border.color: root.outlineColor
				border.width: root.checked ||
					root.indeterminate ? 0 : 2

				Behavior on color {
					ColorAnimation {
						duration: M3ETheme.motion.short3
						easing.type: M3ETheme.motion.standard
					}
				}
			}

			M3EIcon {
				anchors.centerIn: box
				name: "check"
				size: 16
				color: root.markColor
				visible: root.checked && !root.indeterminate
				opacity: root.checked ? 1 : 0
			}

			Rectangle {
				anchors.centerIn: box
				width: 10
				height: 2
				radius: 1
				color: root.markColor
				visible: root.indeterminate
			}

			M3EStateLayer {
				anchors.fill: parent
				radius: width / 2
				color: root.checked ?
					M3ETheme.colors.primary :
					M3ETheme.colors.onSurface
				pressed: root.pressed
				hovered: root.hovered
				focused: root.focused && !root.pressed
			}

			Rectangle {
				anchors.fill: parent
				anchors.margins: -1
				radius: width / 2
				color: "transparent"
				border.color: root.enabled ?
					M3ETheme.colors.primary :
					M3ETheme.withOpacity(
						M3ETheme.colors.onSurface, 0.38)
				border.width: 2
				visible: root.focused && root.enabled
			}
		}

		M3EText {
			text: root.text
			role: "bodyLarge"
			color: root.enabled ?
				M3ETheme.colors.onSurface :
				M3ETheme.withOpacity(
					M3ETheme.colors.onSurface, 0.38)
			visible: root.text !== ""
			anchors.verticalCenter: parent.verticalCenter
		}
	}
}
