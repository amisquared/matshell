# M3E

Material 3 Expressive components for Qt Quick and Quickshell. The library
lives in `src/m3e` and is intentionally independent of any shell or
compositor code.

## Requirements

- Qt 6.9 or newer. Shadows use `QtQuick.Effects.RectangularShadow`.
- Quickshell 0.2.1 or newer when using the components from a Quickshell
  configuration. Plain `qml`/`qmlscene` works too.

## Importing

From a QML file at the repository root:

```qml
import "src/m3e"
```

Or put `src` on the import path and use the module name:

```sh
QML_IMPORT_PATH="$PWD/src" qs -p shell.qml
```

```qml
import m3e
```

## Quick start

```qml
import QtQuick
import "src/m3e"

Rectangle {
    anchors.fill: parent
    color: M3ETheme.colors.surface

    M3EButton {
        anchors.centerIn: parent
        text: "Save"
        icon: "check"
        onClicked: console.log("saved")
    }
}
```

`M3ETheme` is a singleton. Configure it directly:

```qml
Component.onCompleted: {
    M3ETheme.mode = "dark";        // "light", "dark", or "auto"
    M3ETheme.seedColor = "#0B57D0";
    M3ETheme.contrastLevel = 0;    // 0.0 - 1.0
}
```

In `auto` mode bind `M3ETheme.systemDark` to the compositor preference.

## Theming

- `M3ETheme.colors` is a JavaScript object containing the full Material 3
  role set (`primary`, `onPrimary`, `surface`, `surfaceContainer`, ...).
- `M3ETheme.seedColor` generates perceptual OKLCH palettes. Set
  `M3ETheme.customColors` to a complete scheme object to override them.
- `M3ETheme.typography` contains the M3 type scale. Use
  `M3EText { role: "headlineSmall" }` instead of setting fonts by hand.
- `M3ETheme.shapes`, `M3ETheme.motion`, `M3ETheme.elevation`, and
  `M3ETheme.state` expose shape radii, durations/easings/springs,
  shadow levels, and state-layer opacities.
- `M3ETheme.fontFamily` defaults to `Noto Sans`. Set it to change the
  whole type scale.

A custom scheme can be generated without touching the singleton:

```qml
M3EColorScheme {
    id: scheme
    seedColor: "#B3261E"
    dark: true
}
```

## Icons

Material Symbols Regular and Filled are bundled, so icons work without a
system font. Pass the upstream icon name:

```qml
M3EIcon { name: "home"; size: 24 }
M3EIcon { name: "settings"; filled: true }
M3EIconButton { icon: "search"; tooltip: "Search" }
```

The full Material Symbols name map is in `src/m3e/js/icons.js`. A numeric
codepoint string such as `"e88a"` also works.

## Components

| Area | Types |
| --- | --- |
| Foundation | `M3ETheme`, `M3EColorScheme`, `M3EText`, `M3EIcon`, `M3ESurface`, `M3EDivider`, `M3EStateLayer`, `M3ERipple` |
| Actions | `M3EButton`, `M3EIconButton`, `M3EFab`, `M3ESplitButton`, `M3EFloatingToolbar` |
| Selection | `M3ESwitch`, `M3ECheckbox`, `M3ERadioButton`, `M3ESlider`, `M3ESegmentedButton`, `M3EChip` |
| Text input | `M3ETextField`, `M3ESearchBar` |
| Containment | `M3ECard`, `M3EListItem`, `M3EMenu`, `M3EDialog`, `M3EBottomSheet`, `M3ESnackbar`, `M3ETooltip` |
| Navigation | `M3ENavigationBar`, `M3ENavigationRail`, `M3ENavigationDrawer`, `M3ETopAppBar`, `M3EBottomAppBar`, `M3ETabs` |
| Feedback | `M3EProgressLinear`, `M3EProgressCircular`, `M3ELoadingIndicator`, `M3EBadge` |

All interactive components support hover, focus, pressed, and disabled
states. Buttons, chips, list items, tabs, and navigation items expose
`clicked`/`activated`/`toggled` signals and use state layers and ripples.

## Gallery

`src/m3e/examples/gallery.qml` is a plain Qt Quick window that exercises
the component set. It is not a shell.

```sh
qml -I src src/m3e/examples/gallery.qml
```

## Checks

```sh
node tests/color-check.js
QML_IMPORT_PATH=src qmltestrunner -input tests/tst_m3e.qml
```

## Notices

The bundled Material Symbols fonts and codepoints are from
`google/material-design-icons`, licensed under Apache-2.0. See
`NOTICE.md` and `LICENSES/Apache-2.0.txt`.
