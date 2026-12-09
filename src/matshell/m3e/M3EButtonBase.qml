import QtQuick

Item {
	id: root

	property bool checkable: false
	property bool checked: false
	property bool interactive: true
	property bool hovered: false
	property bool pressed: false
	property real pressX: width / 2
	property real pressY: height / 2
	readonly property bool focused: root.activeFocus
	readonly property bool on: root.checkable ? root.checked : false

	signal clicked()
	signal pressStarted()
	signal pressEnded()
	signal longPressed()
	signal toggled(bool checked)

	activeFocusOnTab: root.enabled && root.interactive
	Accessible.role: Accessible.Button
	Accessible.onPressAction: root.activate()

	function activate() {
		if (!root.enabled || !root.interactive)
			return;
		if (root.checkable) {
			root.checked = !root.checked;
			root.toggled(root.checked);
		}
		root.clicked();
	}

	function pressAt(x, y) {
		root.pressX = x;
		root.pressY = y;
		root.pressed = true;
		root.pressStarted();
	}

	function release() {
		if (!root.pressed)
			return;
		root.pressed = false;
		root.pressEnded();
	}

	onEnabledChanged: {
		if (!root.enabled) {
			root.hovered = false;
			root.pressed = false;
		}
	}

	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.NoButton
		hoverEnabled: true
		cursorShape: root.enabled && root.interactive ?
			Qt.PointingHandCursor : Qt.ArrowCursor
		onEntered: root.hovered = root.enabled && root.interactive
		onExited: root.hovered = false
	}

	TapHandler {
		id: tap

		acceptedButtons: Qt.LeftButton
		enabled: root.enabled && root.interactive

		onPressedChanged: {
			if (pressed) {
				root.pressAt(tap.point.position.x,
					tap.point.position.y);
			} else {
				root.release();
			}
		}

		onTapped: root.activate()
		onLongPressed: root.longPressed()
	}

	Keys.onPressed: function(event) {
		if (!root.enabled)
			return;
		if (event.key === Qt.Key_Space ||
				event.key === Qt.Key_Return ||
				event.key === Qt.Key_Enter) {
			if (!event.isAutoRepeat)
				root.pressAt(root.width / 2, root.height / 2);
			event.accepted = true;
		}
	}

	Keys.onReleased: function(event) {
		if (!root.enabled)
			return;
		if (event.key === Qt.Key_Space ||
				event.key === Qt.Key_Return ||
				event.key === Qt.Key_Enter) {
			root.release();
			if (!event.isAutoRepeat)
				root.activate();
			event.accepted = true;
		}
	}
}
