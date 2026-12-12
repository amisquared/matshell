import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import matshell.m3e
import matshell.components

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

	M3ESurface {
		id: surface
		anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
		height: barRoot.barSize
		radius: 0
		color: barRoot.bezelColor

	}

	Shape {
		id: cornerBL
		width: barRoot.cornerRadius
		height: barRoot.cornerRadius
		anchors { left: parent.left; bottom: surface.top }

		ShapePath {
			fillColor: barRoot.bezelColor
			strokeColor: "transparent"
			startX: 0
			startY: 0
			PathAngleArc {
				centerX: cornerBL.width
				centerY: 0
				radiusX: cornerBL.width
				radiusY: cornerBL.height
				startAngle: 180
				sweepAngle: -90
			}
			PathLine { x: 0; y: cornerBL.height }
			PathLine { x: 0; y: 0 }
		}
	}

	Shape {
		id: cornerBR
		width: barRoot.cornerRadius
		height: barRoot.cornerRadius
		anchors { right: parent.right; bottom: surface.top }

		ShapePath {
			fillColor: barRoot.bezelColor
			strokeColor: "transparent"
			startX: cornerBR.width
			startY: 0
			PathAngleArc {
				centerX: 0
				centerY: 0
				radiusX: cornerBR.width
				radiusY: cornerBR.height
				startAngle: 0
				sweepAngle: 90
			}
			PathLine { x: cornerBR.width; y: cornerBR.height }
			PathLine { x: cornerBR.width; y: 0 }
		}
	}
}