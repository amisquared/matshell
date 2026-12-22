pragma Singleton

import QtQuick
import Quickshell.Io

QtObject {
    id: root

    property var wallpapers: []
    property bool ready: false
    property string lastError: ""

    function refresh() {
        if (scanProcess.running)
            return;

        scanProcess.exec(["python3", "-c", scannerScript,
            Paths.picturesDir]);
    }

    readonly property Process scanProcess: Process {
        stdout: StdioCollector {
            id: stdoutCollector
            waitForEnd: true
        }

        stderr: StdioCollector {
            id: stderrCollector
            waitForEnd: true
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.lastError = stderrCollector.text.trim()
                    || "Wallpaper scanner exited with code " + exitCode;
                console.warn("WallpaperScanner:", root.lastError);
                return;
            }

            try {
                const parsed = JSON.parse(stdoutCollector.text);
                if (!Array.isArray(parsed))
                    throw new Error("expected an array");

                root.wallpapers = parsed;
                root.ready = true;
                root.lastError = "";
            } catch (e) {
                root.lastError = String(e);
                console.warn("WallpaperScanner:", root.lastError);
            }
        }
    }

    // Scans the top level of the pictures directory for images.
    // Hidden files are skipped; newest files come first.
    readonly property string scannerScript: `
import json, os, sys

def main():
    base = sys.argv[1]
    exts = {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".avif"}
    seen = set()
    items = []

    if os.path.isdir(base):
        for fn in sorted(os.listdir(base)):
            if fn.startswith("."):
                continue
            path = os.path.join(base, fn)
            if not os.path.isfile(path):
                continue
            if os.path.splitext(fn)[1].lower() not in exts:
                continue
            real = os.path.realpath(path)
            if real in seen:
                continue
            seen.add(real)
            try:
                modified = os.path.getmtime(path)
            except OSError:
                modified = 0
            items.append({
                "path": path,
                "name": os.path.splitext(fn)[0],
                "modified": modified,
            })

    items.sort(key=lambda item: (-item["modified"],
        item["name"].lower(), item["path"]))
    for item in items:
        del item["modified"]
    sys.stdout.write(json.dumps(items))

main()
`

    Component.onCompleted: refresh()
}
