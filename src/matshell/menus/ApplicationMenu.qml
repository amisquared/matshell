import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import matshell.m3e
import matshell.services

PanelWindow {
    id: root

    anchors { top: true; left: true; right: true; bottom: true }
    exclusiveZone: 0
    color: "transparent"
    visible: root.opened || root.closing

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "matshell_launcher"
    WlrLayershell.keyboardFocus: root.opened
        ? WlrKeyboardFocus.OnDemand
        : WlrKeyboardFocus.None

    property bool opened: false
    property bool closing: false
    property string query: ""
    property int selectedIndex: 0

    readonly property var results: root.filterApps(AppScanner.entries, root.query)

    signal closeRequested()

    function open() {
        root.opened = true;
    }

    function close() {
        root.opened = false;
    }

    function toggle() {
        root.opened = !root.opened;
    }

    function iconSource(icon) {
        if (!icon)
            return "";
        if (icon.charAt(0) === "/")
            return "file://" + icon;
        return Quickshell.iconPath(icon, "application-x-generic");
    }

    function matchesWordPrefix(text, q) {
        const words = text.split(/[\s\-_.]+/);
        for (let i = 0; i < words.length; i++) {
            if (words[i].startsWith(q))
                return true;
        }
        return false;
    }

    function filterApps(entries, rawQuery) {
        if (!entries)
            return [];

        const q = rawQuery.trim().toLowerCase();
        if (q === "")
            return entries;

        const tokens = q.split(/\s+/).filter((token) => token.length > 0);
        const scored = [];

        for (let i = 0; i < entries.length; i++) {
            const entry = entries[i];
            const name = (entry.name || "").toLowerCase();
            const generic = (entry.generic || "").toLowerCase();
            const comment = (entry.comment || "").toLowerCase();
            const haystack = name + " " + generic + " " + comment;

            let matchesAll = true;
            for (let t = 0; t < tokens.length; t++) {
                if (haystack.indexOf(tokens[t]) < 0) {
                    matchesAll = false;
                    break;
                }
            }
            if (!matchesAll)
                continue;

            let score;
            if (name === q)
                score = 0;
            else if (name.startsWith(q))
                score = 1;
            else if (root.matchesWordPrefix(name, q))
                score = 2;
            else if (name.indexOf(q) >= 0)
                score = 3;
            else if (generic.startsWith(q))
                score = 4;
            else if (haystack.indexOf(q) >= 0)
                score = 5;
            else
                score = 6;

            scored.push({ entry: entry, score: score, name: name, index: i });
        }

        scored.sort((a, b) => {
            if (a.score !== b.score)
                return a.score - b.score;
            if (a.name !== b.name)
                return a.name < b.name ? -1 : 1;
            return a.index - b.index;
        });

        return scored.map((item) => item.entry);
    }

    function moveSelection(delta) {
        const count = root.results.length;
        if (count === 0)
            return;
        root.selectedIndex = Math.max(0,
            Math.min(count - 1, root.selectedIndex + delta));
        if (list)
            list.positionViewAtIndex(root.selectedIndex, ListView.Contain);
    }

    function launch(entry) {
        if (!entry || !entry.exec || entry.exec.length === 0)
            return;

        let command = entry.exec.slice();
        if (entry.terminal) {
            const configured = Quickshell.env("TERMINAL");
            const terminal = configured ? String(configured).trim() : "";
            command = [terminal !== "" ? terminal : "alacritty",
                "-e"].concat(command);
        }

        Quickshell.execDetached(command);
        root.close();
    }

    function launchSelected() {
        if (root.results.length === 0)
            return;
        const index = Math.max(0,
            Math.min(root.results.length - 1, root.selectedIndex));
        root.launch(root.results[index]);
    }

    function handleKey(event) {
        if (!root.opened)
            return;

        if (event.key === Qt.Key_Escape) {
            root.close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Down) {
            root.moveSelection(1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Up) {
            root.moveSelection(-1);
            event.accepted = true;
        } else if (event.key === Qt.Key_PageDown) {
            root.moveSelection(5);
            event.accepted = true;
        } else if (event.key === Qt.Key_PageUp) {
            root.moveSelection(-5);
            event.accepted = true;
        }
    }

    Timer {
        id: closeTimer
        interval: M3ETheme.motion.medium2
        onTriggered: root.closing = false
    }

    onOpenedChanged: {
        if (root.opened) {
            root.closing = false;
            closeTimer.stop();
            root.selectedIndex = 0;
            root.query = "";
            if (field.text !== "")
                field.text = "";
            AppScanner.refresh();
            Qt.callLater(() => field.forceInputFocus());
        } else {
            root.closing = true;
            closeTimer.restart();
        }
    }

    onQueryChanged: {
        root.selectedIndex = 0;
        if (list)
            list.positionViewAtBeginning();
    }

    onResultsChanged: {
        if (root.selectedIndex >= root.results.length)
            root.selectedIndex = Math.max(0, root.results.length - 1);
    }

    Connections {
        target: root.opened ? field.textInput : null
        function onTextChanged() {
            if (root.query !== field.text)
                root.query = field.text;
        }
    }

    Rectangle {
        id: scrim
        anchors.fill: parent
        color: M3ETheme.withOpacity(M3ETheme.colors.scrim, 0.36)
        opacity: root.opened ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3ETheme.motion.medium2
                easing.type: M3ETheme.motion.emphasized
            }
        }

        TapHandler {
            onTapped: (eventPoint) => {
                const point = card.mapFromItem(scrim, eventPoint.position);
                if (!card.contains(point))
                    root.close();
            }
        }
    }

    M3ESurface {
        id: card
        anchors.centerIn: parent
        width: Math.min(620, parent.width - 64)
        height: Math.min(560, parent.height - 96)
        radius: M3ETheme.shapes.extraLarge
        color: M3ETheme.colors.surfaceContainerLow
        elevation: 3
        clipContent: true

        opacity: root.opened ? 1 : 0
        scale: root.opened ? 1 : 0.96

        Behavior on opacity {
            NumberAnimation {
                duration: M3ETheme.motion.medium2
                easing.type: M3ETheme.motion.emphasized
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: M3ETheme.motion.medium2
                easing.type: M3ETheme.motion.emphasized
            }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            Keys.enabled: root.opened
            Keys.priority: Keys.BeforeItem
            Keys.onPressed: (event) => root.handleKey(event)

            M3ETextField {
                id: field
                Layout.fillWidth: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                Layout.topMargin: 16
                Layout.bottomMargin: 12
                variant: "outlined"
                shape: "full"
                label: "Search apps"
                leadingIcon: "search"
                labelBackground: M3ETheme.colors.surfaceContainerLow
                showClearButton: true
                onAccepted: root.launchSelected()
            }

            M3EDivider {
                Layout.fillWidth: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                color: M3ETheme.colors.outlineVariant
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: 8
                Layout.bottomMargin: 8

                ListView {
                    id: list
                    anchors.fill: parent
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.results
                    visible: root.results.length > 0

                    delegate: M3EButtonBase {
                        id: row

                        readonly property bool selected:
                            index === root.selectedIndex
                        readonly property color textColor: row.selected
                            ? M3ETheme.colors.onSecondaryContainer
                            : M3ETheme.colors.onSurface
                        readonly property color supportingColor: row.selected
                            ? M3ETheme.withOpacity(
                                M3ETheme.colors.onSecondaryContainer, 0.75)
                            : M3ETheme.colors.onSurfaceVariant

                        width: list.width
                        height: 64

                        onClicked: {
                            root.selectedIndex = index;
                            root.launch(modelData);
                        }

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            radius: M3ETheme.shapes.medium
                            color: row.selected
                                ? M3ETheme.colors.secondaryContainer
                                : row.pressed
                                    ? M3ETheme.colors.surfaceContainerHighest
                                    : row.hovered
                                        ? M3ETheme.colors.surfaceContainerHigh
                                        : "transparent"

                            Behavior on color {
                                ColorAnimation {
                                    duration: M3ETheme.motion.short4
                                    easing.type: M3ETheme.motion.standard
                                }
                            }
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            spacing: 14

                            Item {
                                Layout.preferredWidth: 36
                                Layout.preferredHeight: 36
                                Layout.alignment: Qt.AlignVCenter

                                M3EIcon {
                                    anchors.centerIn: parent
                                    name: "apps"
                                    size: 24
                                    color: row.supportingColor
                                    visible: iconImage.status !== Image.Ready
                                }

                                Image {
                                    id: iconImage
                                    anchors.fill: parent
                                    source: root.iconSource(
                                        modelData.icon || "")
                                    sourceSize.width: 36
                                    sourceSize.height: 36
                                    asynchronous: true
                                    fillMode: Image.PreserveAspectFit
                                    visible: status === Image.Ready
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                M3EText {
                                    Layout.fillWidth: true
                                    text: modelData.name || modelData.id || ""
                                    role: "bodyLarge"
                                    elide: Text.ElideRight
                                    color: row.textColor
                                }

                                M3EText {
                                    Layout.fillWidth: true
                                    text: modelData.generic ||
                                        modelData.comment || ""
                                    visible: text !== ""
                                    role: "bodySmall"
                                    elide: Text.ElideRight
                                    color: row.supportingColor
                                }
                            }
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    visible: root.results.length === 0

                    M3EIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: "search_off"
                        size: 32
                        color: M3ETheme.colors.onSurfaceVariant
                    }

                    M3EText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: !AppScanner.ready
                            ? "Loading applications…"
                            : root.query.trim() !== ""
                                ? "No applications found"
                                : "No applications available"
                        role: "bodyMedium"
                        color: M3ETheme.colors.onSurfaceVariant
                    }
                }
            }
        }
    }
}
