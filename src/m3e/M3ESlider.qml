import QtQuick

Item {
	id: root

	property real from: 0
	property real to: 1
	property real value: 0
	property real stepSize: 0
	property string orientation: "horizontal"
	property string label: ""
	property bool hovered: false
	property bool pressed: false
	property bool dragging: false
	property real trackThickness: 4
	property real thumbSize: 20

	readonly property bool vertical: root.orientation === "vertical"
	readonly property real effectiveValue: {
		var low = Math.min(root.from, root.to);
		var high = Math.max(root.from, root.to);
		return Math.max(low, Math.min(high, root.value));
	}
	readonly property real fraction: {
		var span = root.to - root.from;
		if (span === 0)
			return 0;
		return Math.max(0, Math.min(1,
			(root.effectiveValue - root.from) / span));
	}
	readonly property real currentThumbSize:
		root.dragging || root.pressed ? 28 :
		root.hovered ? 24 : root.thumbSize
	readonly property real inset: root.currentThumbSize / 2 + 2
	readonly property real usable: Math.max(0,
		(root.vertical ? root.height : root.width) - root.inset * 2)
	readonly property real thumbCenter:
		root.inset + root.fraction * root.usable

	readonly property color activeColor: root.enabled ?
		M3ETheme.colors.primary :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.38)
	readonly property color inactiveColor: root.enabled ?
		M3ETheme.colors.surfaceContainerHighest :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.12)

	implicitWidth: root.vertical ? 48 : 240
	implicitHeight: root.vertical ? 240 : 48
	activeFocusOnTab: root.enabled
	Accessible.role: Accessible.Slider
	Accessible.name: root.label
	Accessible.pressed: root.pressed

	function setFromPosition(position) {
		var fraction = root.vertical ?
			1 - (position - root.inset) / root.usable :
			(position - root.inset) / root.usable;
		fraction = Math.max(0, Math.min(1, fraction));
		var next = root.from + fraction * (root.to - root.from);
		if (root.stepSize > 0)
			next = Math.round(next / root.stepSize) * root.stepSize;
		root.value = Math.max(Math.min(root.from, root.to),
			Math.min(Math.max(root.from, root.to), next));
	}

	onEnabledChanged: {
		if (!root.enabled) {
			root.hovered = false;
			root.pressed = false;
			root.dragging = false;
		}
	}

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.NoButton
		hoverEnabled: true
		cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
		onEntered: root.hovered = root.enabled
		onExited: root.hovered = false
	}

	TapHandler {
		enabled: root.enabled
		onPressedChanged: {
			if (pressed)
				root.pressed = true;
			else
				root.pressed = false;
		}
		onTapped: {
			root.setFromPosition(
				root.vertical ? point.position.y : point.position.x);
		}
	}

	DragHandler {
		id: drag

		enabled: root.enabled
		target: null
		onActiveChanged: {
			root.dragging = active;
			if (active) {
				root.pressed = true;
				root.setFromPosition(root.vertical ?
					centroid.position.y : centroid.position.x);
			} else {
				root.pressed = false;
			}
		}
		onCentroidChanged: {
			if (active)
				root.setFromPosition(root.vertical ?
					centroid.position.y : centroid.position.x);
		}
	}

	Keys.onPressed: function(event) {
		if (!root.enabled)
			return;
		var step = root.stepSize > 0 ?
			root.stepSize : Math.abs(root.to - root.from) / 20;
		if (event.key === Qt.Key_Right || event.key === Qt.Key_Up) {
			root.value = Math.min(Math.max(root.from, root.to),
				root.effectiveValue + step);
			event.accepted = true;
		} else if (event.key === Qt.Key_Left ||
				event.key === Qt.Key_Down) {
			root.value = Math.max(Math.min(root.from, root.to),
				root.effectiveValue - step);
			event.accepted = true;
		} else if (event.key === Qt.Key_Home) {
			root.value = Math.min(root.from, root.to);
			event.accepted = true;
		} else if (event.key === Qt.Key_End) {
			root.value = Math.max(root.from, root.to);
			event.accepted = true;
		}
	}

	Rectangle {
		id: track
		x: root.vertical ? root.width / 2 - root.trackThickness / 2 :
			root.inset
		y: root.vertical ? root.inset :
			root.height / 2 - root.trackThickness / 2
		width: root.vertical ? root.trackThickness : root.usable
		height: root.vertical ? root.usable : root.trackThickness
		radius: root.trackThickness / 2
		color: root.inactiveColor
	}

	Rectangle {
		id: activeTrack
		x: root.vertical ? track.x :
			root.inset
		y: root.vertical ?
			root.height - root.inset - root.fraction * root.usable :
			track.y
		width: root.vertical ? root.trackThickness :
			root.fraction * root.usable
		height: root.vertical ? root.fraction * root.usable :
			root.trackThickness
		radius: root.trackThickness / 2
		color: root.activeColor
	}

	Rectangle {
		id: halo
		width: 40
		height: 40
		radius: 20
		color: root.activeColor
		opacity: root.pressed ? 0.12 :
			root.hovered ? 0.08 : 0
		x: root.vertical ? root.width / 2 - width / 2 :
			root.thumbCenter - width / 2
		y: root.vertical ?
			root.height - root.thumbCenter - height / 2 :
			root.height / 2 - height / 2

		Behavior on opacity {
			NumberAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}
	}

	Rectangle {
		id: thumb
		width: root.currentThumbSize
		height: root.currentThumbSize
		radius: width / 2
		color: root.activeColor
		x: root.vertical ? root.width / 2 - width / 2 :
			root.thumbCenter - width / 2
		y: root.vertical ?
			root.height - root.thumbCenter - height / 2 :
			root.height / 2 - height / 2

		Behavior on width {
			NumberAnimation {
				duration: M3ETheme.motion.short3
				easing.type: M3ETheme.motion.standard
			}
		}
		Behavior on height {
			NumberAnimation {
				duration: M3ETheme.motion.short3
				easing.type: M3ETheme.motion.standard
			}
		}

		Rectangle {
			anchors.fill: parent
			anchors.margins: -5
			radius: width / 2
			color: "transparent"
			border.color: M3ETheme.colors.primary
			border.width: 2
			visible: root.activeFocus && root.enabled
		}
	}
}
