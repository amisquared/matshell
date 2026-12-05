import QtQuick

Item {
	id: root

	property real from: 0
	property real to: 1
	property real value: 0
	property real stepSize: 0
	property string label: ""
	property real trackThickness: 16
	property real dividerWidth: 4
	property real endDotSize: 5
	property real gap: 12
	property string icon: ""
	property real iconSize: 18
	property real iconPadding: 10
	property color activeColor: M3ETheme.colors.primary
	property color inactiveColor:
		M3ETheme.colors.surfaceContainerHighest
	property color dividerColor: M3ETheme.colors.primary
	property color endDotColor: M3ETheme.colors.surface
	property bool hovered: false
	property bool pressed: false
	property bool dragging: false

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
	readonly property real centerX: root.fraction * root.width
	readonly property real halfSpan: root.dividerWidth / 2 + root.gap
	readonly property real shrink: Math.min(1,
		Math.max(0, root.centerX / Math.max(1, root.halfSpan)),
		Math.max(0, (root.width - root.centerX) /
			Math.max(1, root.halfSpan)))
	readonly property real leftEdge: Math.max(0,
		root.centerX - root.shrink * root.halfSpan)
	readonly property real rightEdge: Math.min(root.width,
		root.centerX + root.shrink * root.halfSpan)
	readonly property real dividerX: Math.max(0,
		Math.min(root.width - root.dividerWidth,
			root.centerX - root.dividerWidth / 2))
	readonly property real handleBase:
		Math.min(root.trackThickness * 2.5, 48)
	readonly property real dividerHeight:
		root.pressed ? root.handleBase + 8 :
		root.hovered ? root.handleBase + 4 :
		root.handleBase
	readonly property real iconCenterX:
		root.width - root.iconPadding - root.iconSize / 2
	readonly property bool iconOnActive:
		root.icon !== "" && root.leftEdge >= root.iconCenterX
	readonly property real trackY:
		(root.height - root.trackThickness) / 2
	readonly property real innerRadius:
		Math.max(1, Math.min(root.trackThickness / 2,
			root.trackThickness * 0.25))

	readonly property color active: root.enabled ?
		root.activeColor :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.38)
	readonly property color inactive: root.enabled ?
		root.inactiveColor :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.12)
	readonly property color divider: root.enabled ?
		root.dividerColor :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.38)
	readonly property color endDot: root.enabled ?
		root.endDotColor : "transparent"

	implicitWidth: 240
	implicitHeight: 56
	activeFocusOnTab: root.enabled
	Accessible.role: Accessible.Slider
	Accessible.name: root.label
	Accessible.pressed: root.pressed

	function setFromPosition(position) {
		var nextFraction = Math.max(0, Math.min(1,
			position / Math.max(1, root.width)));
		var next = root.from + nextFraction *
			(root.to - root.from);
		if (root.stepSize > 0)
			next = Math.round(next / root.stepSize) *
				root.stepSize;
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
		cursorShape: root.enabled ?
			Qt.PointingHandCursor : Qt.ArrowCursor
		onEntered: root.hovered = root.enabled
		onExited: root.hovered = false
	}

	TapHandler {
		enabled: root.enabled
		onPressedChanged: root.pressed = pressed
		onTapped: root.setFromPosition(point.position.x)
	}

	DragHandler {
		enabled: root.enabled
		target: null
		onActiveChanged: {
			root.dragging = active;
			if (active) {
				root.pressed = true;
				root.setFromPosition(
					centroid.position.x);
			} else {
				root.pressed = false;
			}
		}
		onCentroidChanged: {
			if (active)
				root.setFromPosition(
					centroid.position.x);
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
		id: activeSegment
		x: 0
		y: root.trackY
		width: root.leftEdge
		height: root.trackThickness
		radius: 0
		topLeftRadius: height / 2
		bottomLeftRadius: height / 2
		topRightRadius: root.innerRadius
		bottomRightRadius: root.innerRadius
		color: root.active
	}

	Rectangle {
		id: inactiveSegment
		x: root.rightEdge
		y: root.trackY
		width: Math.max(0, root.width - root.rightEdge)
		height: root.trackThickness
		radius: 0
		topLeftRadius: root.innerRadius
		bottomLeftRadius: root.innerRadius
		topRightRadius: height / 2
		bottomRightRadius: height / 2
		color: root.inactive
	}

	Rectangle {
		id: endDot
		width: root.endDotSize
		height: root.endDotSize
		radius: width / 2
		color: root.endDot
		x: root.width - width - 4
		y: (root.height - height) / 2
		visible: root.icon === "" && root.fraction < 0.999
	}

	M3EIcon {
		id: trailingIcon

		width: root.iconSize
		height: root.iconSize
		x: root.width - root.iconPadding - width
		y: (root.height - height) / 2
		name: root.icon
		size: root.iconSize
		color: root.iconOnActive ?
			M3ETheme.colors.onPrimary :
			(root.enabled ? M3ETheme.colors.onSurfaceVariant :
				M3ETheme.withOpacity(
					M3ETheme.colors.onSurface, 0.38))
		visible: root.icon !== ""
		z: 5
	}

	Rectangle {
		id: halo
		width: 48
		height: 48
		radius: width / 2
		color: root.active
		opacity: root.pressed ? 0.12 :
			root.hovered ? 0.08 : 0
		x: root.dividerX + root.dividerWidth / 2 - width / 2
		y: (root.height - height) / 2

		Behavior on opacity {
			NumberAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}
	}

	Rectangle {
		id: divider
		width: root.dividerWidth
		height: root.dividerHeight
		radius: width / 2
		color: root.divider
		x: root.dividerX
		y: (root.height - height) / 2

		Behavior on height {
			NumberAnimation {
				duration: M3ETheme.motion.short3
				easing.type: M3ETheme.motion.standard
			}
		}
	}

	Rectangle {
		anchors.fill: divider
		anchors.margins: -4
		radius: width / 2
		color: "transparent"
		border.color: M3ETheme.colors.primary
		border.width: 2
		visible: root.activeFocus && root.enabled
	}
}
