pragma Singleton

import QtQuick
import Quickshell.Io

QtObject {
    id: root

    property var entries: []
    property bool ready: false
    property string lastError: ""

    function refresh() {
        if (scanProcess.running)
            return;

        scanProcess.exec(["python3", "-c", scannerScript]);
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
                    || "App scanner exited with code " + exitCode;
                console.warn("AppScanner:", root.lastError);
                return;
            }

            try {
                const parsed = JSON.parse(stdoutCollector.text);
                if (!Array.isArray(parsed))
                    throw new Error("expected an array");

                root.entries = parsed;
                root.ready = true;
                root.lastError = "";
            } catch (e) {
                root.lastError = String(e);
                console.warn("AppScanner:", root.lastError);
            }
        }
    }

    // Runs once per refresh. Emits a JSON array of visible applications,
    // deduplicated by desktop ID with XDG directory precedence.
    readonly property string scannerScript: `
import json, os, re, shlex, shutil, sys

def main():
    home = os.path.expanduser("~")
    data_home = os.environ.get("XDG_DATA_HOME") or home + "/.local/share"
    dirs = [data_home + "/applications"]
    for d in (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":"):
        if d:
            dirs.append(d + "/applications")

    current = [x.lower() for x in (os.environ.get("XDG_CURRENT_DESKTOP") or "niri").split(":") if x]
    if not current:
        current = ["niri"]

    seen = set()
    apps = []

    def truthy(props, key):
        return props.get(key, "").strip().lower() == "true"

    for base in dirs:
        if not os.path.isdir(base):
            continue
        for root, subdirs, files in os.walk(base):
            subdirs.sort()
            for fn in sorted(files):
                if not fn.endswith(".desktop"):
                    continue
                path = os.path.join(root, fn)
                did = os.path.relpath(path, base)[:-8].replace(os.sep, "-")
                if did in seen:
                    continue
                seen.add(did)

                props = {}
                in_main = False
                try:
                    with open(path, encoding="utf-8", errors="replace") as f:
                        for line in f:
                            s = line.strip()
                            if not s or s.startswith("#"):
                                continue
                            if s.startswith("[") and s.endswith("]"):
                                in_main = (s == "[Desktop Entry]")
                                continue
                            if not in_main or "=" not in s:
                                continue
                            key, value = s.split("=", 1)
                            key = key.strip()
                            if key and key not in props:
                                props[key] = value.strip()
                except OSError:
                    continue

                if props.get("Type") != "Application":
                    continue
                if truthy(props, "NoDisplay") or truthy(props, "Hidden"):
                    continue

                only = [x.lower() for x in props.get("OnlyShowIn", "").split(";") if x]
                if only and not any(x in only for x in current):
                    continue
                nots = [x.lower() for x in props.get("NotShowIn", "").split(";") if x]
                if any(x in nots for x in current):
                    continue

                try_exec = props.get("TryExec", "")
                if try_exec and shutil.which(try_exec) is None:
                    continue

                exec_line = props.get("Exec", "")
                if not exec_line:
                    continue

                name = props.get("Name", did)

                def replace_code(match):
                    code = match.group(1)
                    if code == "%":
                        return "%"
                    if code == "c":
                        return shlex.quote(name)
                    if code == "k":
                        return shlex.quote(path)
                    return ""

                exec_line = re.sub(r"%([%fFuUiDdNnvmck])", replace_code, exec_line)
                try:
                    argv = shlex.split(exec_line)
                except ValueError:
                    continue
                if not argv:
                    continue

                apps.append({
                    "id": did,
                    "name": name,
                    "generic": props.get("GenericName", ""),
                    "comment": props.get("Comment", ""),
                    "icon": props.get("Icon", ""),
                    "exec": argv,
                    "terminal": truthy(props, "Terminal"),
                    "path": path,
                    "workingDir": props.get("Path", ""),
                })

    apps.sort(key=lambda a: (a["name"].lower(), a["id"].lower()))
    sys.stdout.write(json.dumps(apps))

main()
`

    Component.onCompleted: refresh()
}
