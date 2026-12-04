import QtQuick
import QtTest
import m3e

TestCase {
	id: testRoot

	name: "M3EInteraction"
	when: windowShown

	property bool buttonClicked: false

	Window {
		id: win

		width: 500
		height: 400
		visible: true

		M3EButton {
			id: button

			x: 20
			y: 20
			text: "Click"
			onClicked: testRoot.buttonClicked = true
		}

		M3ESlider {
			id: slider

			x: 20
			y: 100
			width: 240
			from: 0
			to: 100
		}
	}

	function test_buttonClick() {
		buttonClicked = false;
		mouseClick(button, 20, 20);
		tryCompare(this, "buttonClicked", true);
	}

	function test_sliderTap() {
		mouseClick(slider, 200, 24);
		verify(slider.value > 60);
	}
}
