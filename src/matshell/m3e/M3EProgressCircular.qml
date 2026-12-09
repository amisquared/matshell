import QtQuick
import QtQuick.Shapes

Item {
	id: root

	property real value: 0
	property bool indeterminate: false
	property color color: M3ETheme.colors.primary
	property color trackColor: M3ETheme.colors.surfaceContainerHighest
	property real strokeWidth: 4
	property bool showTrack: true

	readonly property real fraction:
		Math.max(0, Math.min(1, root.value))

	implicitWidth: 40
	implicitHeight: 40
	Accessible.role: Accessible.ProgressBar
	Accessible.name: root.indeterminate ? "Loading" :
		Math.round(root.fraction * 100) + "%"

	Shape {
		anchors.fill: parent
		preferredRendererType: Shape.CurveRenderer
		antialiasing: true

		ShapePath {
			fillColor: "transparent"
			strokeColor: root.showTrack && !root.indeterminate ?
				root.trackColor : "transparent"
			strokeWidth: root.strokeWidth
			capStyle: ShapePath.RoundCap

			PathAngleArc {
				centerX: root.width / 2
				centerY: root.height / 2
				radiusX: root.width / 2 - root.strokeWidth / 2
				radiusY: radiusX
				startAngle: -90
				sweepAngle: 359.9
			}
		}

		ShapePath {
			fillColor: "transparent"
			strokeColor: root.color
			strokeWidth: root.strokeWidth
			capStyle: ShapePath.RoundCap

			PathAngleArc {
				id: arc

				centerX: root.width / 2
				centerY: root.height / 2
				radiusX: root.width / 2 - root.strokeWidth / 2
				radiusY: radiusX
				startAngle: -90
				sweepAngle: root.indeterminate ?
					120 : Math.max(0.01, 360 * root.fraction)

				SequentialAnimation on startAngle {
					running: root.indeterminate
					loops: Animation.Infinite

					NumberAnimation {
						from: 0
						to: 450
						duration: 1000
					}
					NumberAnimation {
						from: 450
						to: 1080
						duration: 1000
					}
				}

				SequentialAnimation on sweepAngle {
					running: root.indeterminate
					loops: Animation.Infinite

					NumberAnimation {
						from: 0
						to: 180
						duration: 1000
					}
					NumberAnimation {
						from: 180
						to: 0
						duration: 1000
					}
				}
			}
		}
	}
}
