pragma ComponentBehavior: Bound
import QtQuick
import m3e

Window {
	id: root

	width: 1080
	height: 820
	visible: true
	color: M3ETheme.colors.surface

	property bool dialogOpen: false
	property bool snackbarOpen: false
	property bool sheetOpen: false
	property bool notifications: true
	property bool wifi: true
	property int volume: 60

	Rectangle {
		anchors.fill: parent
		color: M3ETheme.colors.surface

		Column {
			anchors.fill: parent

			M3ETopAppBar {
				width: parent.width
				title: "M3E Gallery"
				subtitle: "Material 3 Expressive for Qt Quick"
				actions: [M3ETheme.dark ?
					"light_mode" : "dark_mode", "tune"]
				onActionClicked: function(index) {
					if (index === 0)
						M3ETheme.mode = M3ETheme.dark ?
							"light" : "dark";
				}
			}

			Flickable {
				width: parent.width
				height: parent.height - 64
				contentWidth: width
				contentHeight: gallery.implicitHeight + 48
				clip: true
				boundsBehavior: Flickable.StopAtBounds

				Column {
					id: gallery

					x: 32
					y: 24
					width: parent.width - 64
					spacing: 24

					Row {
						width: parent.width
						spacing: 8

						M3EText {
							text: "Seed color"
							role: "labelLarge"
							anchors.verticalCenter:
								parent.verticalCenter
						}

						Repeater {
							model: [
								"#6750A4", "#0B57D0",
								"#006A6A", "#8B5000",
								"#B3261E", "#4A6363"
							]

							delegate: Rectangle {
								id: swatch

								required property var modelData

								width: 28
								height: 28
								radius: 14
								color: modelData
								border.width:
									M3ETheme.seedColor ===
									modelData ? 3 : 0
								border.color:
									M3ETheme.colors.onSurface

								TapHandler {
									onTapped:
										M3ETheme.seedColor =
										swatch.modelData
								}
							}
						}
					}

					M3ECard {
						width: parent.width
						height: buttons.implicitHeight + 48
						variant: "outlined"

						Column {
							id: buttons

							anchors.fill: parent
							spacing: 16

							M3EText {
								text: "Buttons"
								role: "titleLarge"
							}

							Row {
								spacing: 12

								M3EButton { text: "Filled" }
								M3EButton {
									text: "Tonal"
									variant: "tonal"
								}
								M3EButton {
									text: "Elevated"
									variant: "elevated"
								}
								M3EButton {
									text: "Outlined"
									variant: "outlined"
								}
								M3EButton {
									text: "Text"
									variant: "text"
								}
								M3EButton {
									text: "Disabled"
									enabled: false
								}
							}

							Row {
								spacing: 12

								M3EButton {
									text: "Add"
									icon: "add"
								}
								M3EButton {
									text: "Loading"
									loading: true
								}
								M3EIconButton { icon: "favorite" }
								M3EIconButton {
									icon: "settings"
									variant: "filled"
								}
								M3EIconButton {
									icon: "notifications"
									variant: "tonal"
									tooltip: "Notifications"
								}
								M3EIconButton {
									icon: "edit"
									variant: "outlined"
								}
								M3EIconButton {
									icon: "bookmark"
									checkable: true
									checked: true
								}
							}

							Row {
								spacing: 12

								M3EChip {
									text: "Assist"
									icon: "event"
								}
								M3EChip {
									text: "Filter"
									variant: "filter"
									checked: true
								}
								M3EChip {
									text: "Input"
									variant: "input"
									removable: true
								}
								M3EChip {
									text: "Suggestion"
									variant: "suggestion"
									icon: "lightbulb"
								}
							}

							Row {
								spacing: 16

								M3EFab { icon: "add" }
								M3EFab {
									icon: "edit"
									text: "Compose"
								}
								M3EFab {
									icon: "mic"
									variant: "secondary"
								}
							}
						}
					}

					M3ECard {
						width: parent.width
						height: selection.implicitHeight + 48

						Column {
							id: selection

							anchors.fill: parent
							spacing: 16

							M3EText {
								text: "Selection"
								role: "titleLarge"
							}

							Row {
								spacing: 32

								Column {
									spacing: 8
									M3ESwitch {
										text: "Wi-Fi"
										checked: root.wifi
										onToggled:
											root.wifi = checked
									}
									M3ECheckbox {
										text: "Notifications"
										checked:
											root.notifications
										onToggled:
											root.notifications =
											checked
									}
									M3ERadioButton {
										text: "Option one"
										checked: true
									}
									M3ERadioButton {
										text: "Option two"
									}
								}

								Column {
									spacing: 12
									width: 320

									M3EText {
										text: "Volume"
										role: "labelLarge"
									}
									M3ESlider {
										width: parent.width
										from: 0
										to: 100
										value: root.volume
										stepSize: 1
										onValueChanged:
											root.volume = value
									}
									M3EText {
										text: root.volume + "%"
										role: "bodySmall"
									}
								}
							}

							Row {
								spacing: 16
								width: parent.width

								M3ETextField {
									width: 360
									label: "Full name"
									text: "Ami Listopad"
								}
								M3ETextField {
									width: 360
									variant: "outlined"
									label: "Email"
									leadingIcon: "mail"
									supportingText:
										"We will never share it."
								}
							}
						}
					}

					M3ECard {
						width: parent.width
						height: navigation.implicitHeight + 48

						Column {
							id: navigation

							anchors.fill: parent
							spacing: 16

							M3EText {
								text: "Navigation"
								role: "titleLarge"
							}

							M3ETabs {
								width: parent.width
								model: [
									"Overview", "Activity",
									"Settings"
								]
								currentIndex: 1
							}

							Row {
								spacing: 16

								M3ESegmentedButton {
									width: 360
									model: [
										{ label: "Day",
										  icon: "light_mode" },
										{ label: "Week",
										  icon: "calendar_view_week" },
										{ label: "Month",
										  icon: "calendar_month" }
									]
									selectedIndex: 1
								}

								M3ESplitButton {
									text: "Send"
									icon: "send"
								}
								M3ESplitButton {
									text: "Save"
									icon: "save"
									variant: "tonal"
								}
							}

							M3EListItem {
								width: parent.width
								headline: "Ami Listopad"
								supportingText:
									"Hey, are we still on for lunch?"
								leadingText: "A"
								trailingText: "12:42"
							}

							M3EListItem {
								width: parent.width
								headline: "Design review"
								supportingText:
									"Updated the component gallery"
								leadingIcon: "groups"
								trailingIcon: "chevron_right"
								showDivider: true
							}

							M3ENavigationBar {
								width: parent.width
								model: [
									{ icon: "home",
									  label: "Home" },
									{ icon: "search",
									  label: "Search" },
									{ icon: "notifications",
									  label: "Alerts",
									  badgeDot: true },
									{ icon: "person",
									  label: "You" }
								]
								currentIndex: 1
							}
						}
					}

					M3ECard {
						width: parent.width
						height: expressive.implicitHeight + 48

						Column {
							id: expressive

							anchors.fill: parent
							spacing: 16

							M3EText {
								text: "Expressive"
								role: "titleLarge"
							}

							M3ESearchBar {
								width: parent.width
								placeholderText:
									"Search apps"
								trailingText: "A"
							}

							M3EFloatingToolbar {
								anchors.horizontalCenter:
									parent.horizontalCenter
								M3EIconButton { icon: "undo" }
								M3EIconButton { icon: "redo" }
								M3EDivider {
									vertical: true
									height: 32
								}
								M3EIconButton {
									icon: "format_bold"
								}
								M3EIconButton {
									icon: "format_italic"
								}
								M3EIconButton {
									icon: "more_vert"
								}
							}

							Row {
								spacing: 24
								width: parent.width

								Column {
									spacing: 12
									width: parent.width /
										2 - 12

									M3EProgressLinear {
										width: parent.width
										value: 0.62
									}
									M3EProgressLinear {
										width: parent.width
										indeterminate: true
									}
								}

								Row {
									spacing: 24
									M3EProgressCircular {
										width: 48
										height: 48
										value: 0.7
									}
									M3EProgressCircular {
										width: 48
										height: 48
										indeterminate: true
									}
									M3ELoadingIndicator {
										size: 48
									}
								}
							}
						}
					}

					M3ECard {
						width: parent.width
						height: feedback.implicitHeight + 48

						Column {
							id: feedback

							anchors.fill: parent
							spacing: 16

							M3EText {
								text: "Feedback"
								role: "titleLarge"
							}

							Row {
								spacing: 12

								M3EButton {
									text: "Open dialog"
									icon: "chat"
									onClicked:
										root.dialogOpen = true
								}
								M3EButton {
									text: "Show snackbar"
									variant: "tonal"
									icon: "notifications"
									onClicked:
										root.snackbarOpen = true
								}
								M3EButton {
									text: "Open sheet"
									variant: "outlined"
									icon: "upload"
									onClicked:
										root.sheetOpen = true
								}
							}
						}
					}

					M3EText {
						text: "Built with M3E"
						role: "bodySmall"
						color: M3ETheme.colors.onSurfaceVariant
					}
				}
			}
		}

		M3EDialog {
			anchors.fill: parent
			opened: root.dialogOpen
			icon: "delete"
			title: "Delete conversation?"
			text: "This action cannot be undone. All messages " +
				"will be removed."
			actions: ["Cancel", "Delete"]
			onActionClicked: root.dialogOpen = false
			onClosed: root.dialogOpen = false
		}

		M3ESnackbar {
			anchors.horizontalCenter: parent.horizontalCenter
			anchors.bottom: parent.bottom
			anchors.bottomMargin: 24
			width: Math.min(560, parent.width - 32)
			opened: root.snackbarOpen
			message: "Message archived"
			actionText: "Undo"
			showClose: true
			onActionClicked: root.snackbarOpen = false
			onClosed: root.snackbarOpen = false
		}

		M3EBottomSheet {
			anchors.fill: parent
			opened: root.sheetOpen
			title: "Share"
			sheetHeight: 300
			onClosed: root.sheetOpen = false

			Column {
				spacing: 16
				M3EText {
					text: "Share this item"
					role: "bodyMedium"
				}
				Row {
					spacing: 12
					M3EIconButton {
						icon: "link"
						variant: "tonal"
					}
					M3EIconButton {
						icon: "mail"
						variant: "tonal"
					}
					M3EIconButton {
						icon: "chat"
						variant: "tonal"
					}
					M3EButton {
						text: "Copy link"
						icon: "content_copy"
					}
				}
			}
		}
	}
}
