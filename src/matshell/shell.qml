import Quickshell
import QtQuick

ShellRoot {
	Bar { id: bar }
	QuickPanel {
		id: quickPanel
		opened: true
	}

	Connections {
		target: bar
		function onQuickPanelRequested() {
			quickPanel.toggle();
		}
	}
}
