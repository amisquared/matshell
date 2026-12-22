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
    WlrLayershell.namespace: "matshell_wallpapers"
    WlrLayershell.keyboardFocus: root.opened
        ? WlrKeyboardFocus.OnDemand
        : WlrKeyboardFocus.None

    property bool opened: false
    property bool closing: false
    property string query: ""
    property int selectedIndex: 0
    property var service: null

    readonly property int columns: 2
    readonly property var results:
        root.filterWallpapers(WallpaperScanner.wallpapers, root.query)

    function open() {
        root.opened = true;
    }

    function close() {
        root.opened = false;
    }

    function toggle() {
        root.opened = !root.opened;
    }

    function matchesWordPrefix(text, q) {
        const words = text.split(/[\s\-_.]+/);
        for (let i = 0; i < words.length; i++) {
            if (words[i].startsWith(q))
                return true;
        }
        return false;
    }

    function filterWallpapers(entries, rawQuery) {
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
            const path = (entry.path || "").toLowerCase();
            const haystack = name + " " + path;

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
            else if (path.indexOf(q) >= 0)
                score = 4;
            else
                score = 5;

            scored.push({ entry: entry, score: score, index: i });
        }

        scored.sort((a, b) => {
            if (a.score !== b.score)
                return a.score - b.score;
            return a.index - b.index;
        });

        return scored.map((item) => item.entry);
    }

    function moveSelection(dx, dy) {
        const count = root.results.length;
        if (count === 0)
            return;

        let index = Math.max(0, Math.min(count - 1, root.selectedIndex));

        if (dx !== 0) {
            index = Math.max(0, Math.min(count - 1, index + dx));
        } else if (dy !== 0) {
            const columns = root.columns;
            const row = Math.floor(index / columns);
            const col = index % columns;
            const maxRow = Math.floor((count - 1) / columns);
            const newRow = Math.max(0, Math.min(maxRow, row + dy));
            let target = newRow * columns + col;
            if (target >= count)
                target = count - 1;
            index = target;
        }

        root.selectedIndex = index;
        if (grid)
            grid.positionViewAtIndex(index, GridView.Contain);
    }

    function choose(entry) {
        if (!entry)
            return;
        if (root.service)
            root.service.setWallpaper(entry.path);
        root.close();
    }

    function chooseSelected() {
        if (root.results.length === 0)
            return;
        const index = Math.max(0,
            Math.min(root.results.length - 1, root.selectedIndex));
        root.choose(root.results[index]);
    }

    function handleKey(event) {
        if (!root.opened)
            return;

        if (event.key === Qt.Key_Escape) {
            root.close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Right) {
            root.moveSelection(1, 0);
            event.accepted = true;
        } else if (event.key === Qt.Key_Left) {
            root.moveSelection(-1, 0);
            event.accepted = true;
        } else if (event.key === Qt.Key_Down) {
            root.moveSelection(0, 1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Up) {
            root.moveSelection(0, -1);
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
            WallpaperScanner.refresh();
            Qt.callLater(() => field.forceInputFocus());
        } else {
            root.closing = true;
            closeTimer.restart();
        }
    }

    onQueryChanged: {
        root.selectedIndex = 0;
        if (grid)
            grid.positionViewAtBeginning();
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
        width: Math.min(720, parent.width - 64)
        height: Math.min(620, parent.height - 96)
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
                label: "Search wallpapers"
                leadingIcon: "search"
                labelBackground: M3ETheme.colors.surfaceContainerLow
                showClearButton: true
                onAccepted: root.chooseSelected()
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

                GridView {
                    id: grid
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.topMargin: 8
                    anchors.bottomMargin: 8
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    cellWidth: width / 2
                    cellHeight: Math.ceil(cellWidth * 9 / 16) + 44
                    model: root.results
                    visible: root.results.length > 0

                    delegate: Item {
                        id: cell
                        required property var modelData
                        required property int index

                        readonly property bool selected:
                            index === root.selectedIndex
                        readonly property bool current:
                            root.service && root.service.path === modelData.path

                        width: grid.cellWidth
                        height: grid.cellHeight

                        M3EButtonBase {
                            id: tile
                            anchors.fill: parent
                            anchors.margins: 4

                            onClicked: {
                                root.selectedIndex = cell.index;
                                root.choose(cell.modelData);
                            }

                            M3ESurface {
                                anchors.fill: parent
                                radius: M3ETheme.shapes.large
                                color: cell.selected
                                    ? M3ETheme.colors.secondaryContainer
                                    : tile.hovered
                                        ? M3ETheme.colors.surfaceContainerHighest
                                        : M3ETheme.colors.surfaceContainerHigh
                                borderColor: cell.selected || cell.current
                                    ? M3ETheme.colors.primary
                                    : "transparent"
                                borderWidth: cell.selected || cell.current
                                    ? 2 : 0
                                clipContent: true

                                Item {
                                    anchors.fill: parent

                                    Item {
                                        id: preview
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        height: parent.height - 36
                                        clip: true

                                        M3EIcon {
                                            anchors.centerIn: parent
                                            name: "image"
                                            size: 40
                                            color: M3ETheme.colors.onSurfaceVariant
                                            visible: wallpaperImage.status
                                                !== Image.Ready
                                        }

                                        Image {
                                            id: wallpaperImage
                                            anchors.fill: parent
                                            source: "file://" + cell.modelData.path
                                            sourceSize.width: 480
                                            sourceSize.height: 270
                                            asynchronous: true
                                            cache: false
                                            fillMode: Image.PreserveAspectCrop
                                            visible: status === Image.Ready
                                        }
                                    }

                                    Item {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        height: 36

                                        M3EText {
                                            anchors.fill: parent
                                            anchors.leftMargin: 12
                                            anchors.rightMargin: 12
                                            verticalAlignment: Text.AlignVCenter
                                            text: cell.modelData.name ||
                                                cell.modelData.path || ""
                                            role: "labelMedium"
                                            elide: Text.ElideMiddle
                                            color: cell.selected
                                                ? M3ETheme.colors.onSecondaryContainer
                                                : M3ETheme.colors.onSurface
                                        }
                                    }

                                    Rectangle {
                                        anchors.top: parent.top
                                        anchors.right: parent.right
                                        anchors.topMargin: 8
                                        anchors.rightMargin: 8
                                        width: 26
                                        height: 26
                                        radius: width / 2
                                        color: M3ETheme.colors.primary
                                        visible: cell.current

                                        M3EIcon {
                                            anchors.centerIn: parent
                                            name: "check"
                                            size: 18
                                            color: M3ETheme.colors.onPrimary
                                        }
                                    }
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
                        name: "wallpaper"
                        size: 32
                        color: M3ETheme.colors.onSurfaceVariant
                    }

                    M3EText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: !WallpaperScanner.ready
                            ? "Loading wallpapers…"
                            : root.query.trim() !== ""
                                ? "No wallpapers found"
                                : "No wallpapers available"
                        role: "bodyMedium"
                        color: M3ETheme.colors.onSurfaceVariant
                    }
                }
            }
        }
    }
}
