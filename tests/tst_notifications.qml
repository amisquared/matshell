import QtQuick
import Quickshell
import matshell.services

// Runnable check for NotificationService.
//
// The service's local notify() round-trips through the session bus, so the
// test's NotificationServer must own org.freedesktop.Notifications. On a KDE
// session plasmashell already holds that name, so run the test in an isolated
// session bus:
//
//   cd /home/novi/matshell
//   dbus-run-session -- sh -c \
//     'QML2_IMPORT_PATH=$PWD/src quickshell -p $PWD/tests/tst_notifications.qml'
//
// The test drives a timed sequence of asserts and writes a PASS/FAIL report
// to /tmp/matshell_tst_notifications.out, then quits. Read that file to see
// the result (quickshell swallows QML console.log output).

ShellRoot {
    id: root

    property int step: 0
    property var results: []

    NotificationService { id: service }

    function record(name, ok, detail) {
        root.results.push((ok ? "PASS " : "FAIL ") + name +
            (detail !== undefined ? "  [" + detail + "]" : ""))
    }

    function flushAndQuit() {
        const failed = root.results.some(function (r) {
            return r.indexOf("FAIL") === 0
        })
        const summary = (failed ? "RESULT: FAIL" : "RESULT: PASS") + "\n" +
            root.results.join("\n")
        Quickshell.execDetached(["bash", "-c",
            "cat > /tmp/matshell_tst_notifications.out <<'MEOF'\n" +
            summary + "\nMEOF"
        ])
        driver.stop()
        Qt.quit()
    }

    Timer {
        id: driver
        interval: 700
        repeat: true
        running: true

        onTriggered: {
            switch (root.step) {
            case 0:
                service.notify({
                    title: "Local title",
                    body: "Local body",
                    appIcon: "application-x-generic",
                    actions: ["open", "Open"],
                    inlineReply: true,
                    placeholder: "Reply here"
                })
                root.step = 1
                break

            case 1: {
                const list = service.list.values
                const n = list.length ? list[list.length - 1] : null
                record("local.tracked", service.count >= 1 && n !== null,
                    "count=" + service.count)
                if (n) {
                    record("local.summary", n.summary === "Local title",
                        "got=" + n.summary)
                    record("local.body", n.body === "Local body",
                        "got=" + n.body)
                    record("local.appIcon",
                        n.appIcon === "application-x-generic",
                        "got=" + n.appIcon)
                    record("local.inlineReply", n.hasInlineReply === true,
                        "got=" + n.hasInlineReply)
                    record("local.placeholder",
                        n.inlineReplyPlaceholder === "Reply here",
                        "got=" + n.inlineReplyPlaceholder)
                    record("local.action",
                        n.actions.length >= 1 &&
                        n.actions[0].identifier === "open" &&
                        n.actions[0].text === "Open",
                        "actions=" + n.actions.length)
                    n.dismiss()
                }
                root.step = 2
                break
            }

            case 2:
                record("local.dismissed", service.count === 0,
                    "count=" + service.count)
                service.notify({
                    title: "With image",
                    image: "/usr/share/icons/Adwaita/16x16/devices/audio-headphones.png"
                })
                root.step = 3
                break

            case 3: {
                const list = service.list.values
                const n = list.length ? list[list.length - 1] : null
                record("image.tracked", n !== null, "count=" + service.count)
                if (n)
                    record("image.image",
                        n.image ===
                        "file:///usr/share/icons/Adwaita/16x16/devices/audio-headphones.png",
                        "got=" + n.image)
                service.clear()
                root.step = 4
                break
            }

            default:
                record("image.cleared", service.count === 0,
                    "count=" + service.count)
                flushAndQuit()
                break
            }
        }
    }
}
