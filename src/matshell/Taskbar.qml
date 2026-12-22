import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQml.Models
import matshell.m3e
import matshell.components
import matshell.services

PanelWindow {
	id: barRoot

	anchors { bottom: true; left: true; right: true }
	property real barSize: 40
	implicitHeight: barRoot.barSize + barRoot.cornerRadius
	exclusiveZone: barRoot.barSize
	color: "transparent"
	WlrLayershell.layer: WlrLayer.Top
	WlrLayershell.namespace: "matshell_status"

	property real cornerRadius: Math.min(12, barRoot.barSize / 2)
	property color bezelColor: M3ETheme.colors.surfaceContainerLow

	signal applicationMenuRequested()

	SortFilterProxyModel {
		id: workspaceWindows

		model: NiriService.windows
		filters: [
			ValueFilter {
				roleName: "workspaceId"
				value: NiriService.focusedWindow ? NiriService.focusedWindow.workspaceId : -1
			}
		]
		sorters: [
			RoleSorter { roleName: "columnIndex" },
			RoleSorter { roleName: "tileIndex" }
		]
	}

	M3ESurface {
		id: surface
		anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
		height: barRoot.barSize
		radius: 0
		color: barRoot.bezelColor

		RowLayout {
			anchors.centerIn: parent
			spacing: 4

			M3EIconButton {
				icon: "apps"
				tooltip: "Applications"
				onClicked: barRoot.applicationMenuRequested()
			}

			Repeater {
				model: workspaceWindows

				delegate: M3EButtonBase {
					id: windowButton
					Layout.preferredWidth: barRoot.barSize
					Layout.preferredHeight: barRoot.barSize
					Accessible.name: model.title

					onClicked: NiriService.focusWindow(model.id)

					M3ESurface {
						anchors.fill: parent
						radius: height / 2
						color: windowButton.pressed ?
							M3ETheme.colors.surfaceContainerHighest :
							windowButton.hovered ?
								M3ETheme.colors.surfaceContainerHigh :
								model.isFocused ?
									M3ETheme.colors.secondaryContainer :
									"transparent"
					}

					Image {
						anchors.centerIn: parent
						source: model.iconPath ? "file://" + model.iconPath : ""
						sourceSize.width: 22
						sourceSize.height: 22
						smooth: true
						visible: model.iconPath !== ""
					}
				}
			}
		}
	}

	Canvas {
		id: cornerBL
		width: barRoot.cornerRadius
		height: barRoot.cornerRadius
		anchors { left: parent.left; bottom: surface.top }

		onPaint: {
			const ctx = getContext("2d");
			ctx.clearRect(0, 0, width, height);
			ctx.fillStyle = barRoot.bezelColor;
			ctx.beginPath();
			ctx.moveTo(0, 0);
			ctx.arc(width, 0, width, Math.PI, Math.PI / 2, true);
			ctx.lineTo(0, height);
			ctx.closePath();
			ctx.fill();
		}
	}

	Canvas {
		id: cornerBR
		width: barRoot.cornerRadius
		height: barRoot.cornerRadius
		anchors { right: parent.right; bottom: surface.top }

		onPaint: {
			const ctx = getContext("2d");
			ctx.clearRect(0, 0, width, height);
			ctx.fillStyle = barRoot.bezelColor;
			ctx.beginPath();
			ctx.moveTo(width, 0);
			ctx.arc(0, 0, width, 0, Math.PI / 2, false);
			ctx.lineTo(width, height);
			ctx.closePath();
			ctx.fill();
		}
	}

	Connections {
		target: barRoot

		function onBezelColorChanged() {
			cornerBL.requestPaint();
			cornerBR.requestPaint();
		}
	}
}