import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
    id: root

    // All tracked notifications. Usable as a QML data model
    // (role: modelData) or as a JS list via .values
    readonly property var list: server.trackedNotifications

    readonly property int count:
        server.trackedNotifications.values.length

    // Notifications currently shown as popups, newest first. A ListModel
    // inserts/removes rows incrementally, so adding one doesn't reset the
    // whole list (which would rebuild and re-animate every open popup).
    property ListModel popups: ListModel {}

    // Do not disturb clears whatever is on screen and suppresses popups.
    property Connections dndConnection: Connections {
        target: Settings

        function onDndChanged() {
            if (Settings.dnd)
                root.popups.clear()
        }
    }

    function _popupIndex(n) {
        for (let i = 0; i < root.popups.count; i++)
            if (root.popups.get(i).n === n)
                return i
        return -1
    }

    function addPopup(n) {
        if (Settings.dnd || root._popupIndex(n) !== -1)
            return
        root.popups.insert(0, { n: n })
    }

    function dropPopup(n) {
        const i = root._popupIndex(n)
        if (i !== -1)
            root.popups.remove(i)
    }

    // expired = true when the popup timed out by itself
    function removePopup(n, expired) {
        if (root._popupIndex(n) === -1)
            return
        root.dropPopup(n)
        if (!n.tracked)
            expired ? n.expire() : n.dismiss()
    }

    signal received(var notification)

    property NotificationServer server: NotificationServer {
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        actionIconsSupported: true
        imageSupported: true
        inlineReplySupported: true

        onNotification: n => {
            if (!n.transient)
                n.tracked = true
            root.addPopup(n)
            root.received(n)
        }
    }

    function _find(id) {
        const values = server.trackedNotifications.values
        for (let i = 0; i < values.length; i++)
            if (values[i].id === id)
                return values[i]
        return null
    }

    // Dismiss a tracked notification by id
    function dismiss(id) {
        const n = _find(id)
        if (n)
            n.dismiss()
    }

    // Send an inline reply to a notification by id
    function reply(id, text) {
        const n = _find(id)
        if (n)
            n.sendInlineReply(text)
    }

    // Invoke a named action on a notification by id
    function invokeAction(id, actionId) {
        const n = _find(id)
        if (!n)
            return
        const actions = n.actions
        for (let i = 0; i < actions.length; i++)
            if (actions[i].identifier === actionId) {
                actions[i].invoke()
                return
            }
    }

    // Dismiss all tracked notifications
    function clear() {
        const values = server.trackedNotifications.values.slice()
        for (let i = 0; i < values.length; i++)
            values[i].dismiss()
    }

    // Push a notification from within the shell.
    //
    // data fields:
    //   title, body, appName, appIcon (XDG icon name), image
    //   (path or URL, sent as the image-path hint), actions
    //   (flat string pairs, e.g. ["open", "Open"]), replaceId,
    //   inlineReply (bool), placeholder (inline reply text),
    //   transient, resident, urgency (0-2), expireTimeout (ms),
    //   desktopEntry
    function notify(data) {
        const app = data.appName !== undefined ?
            String(data.appName) : "matshell"
        const title = data.title !== undefined ?
            String(data.title) : ""
        const body = data.body !== undefined ? String(data.body) : ""
        const icon = data.appIcon !== undefined ?
            String(data.appIcon) : ""
        const timeout = data.expireTimeout !== undefined ?
            data.expireTimeout : 5000
        const replaceId = data.replaceId || 0

        const actions = Array.isArray(data.actions) ?
            data.actions.slice() : []
        if (data.inlineReply)
            actions.push("inline-reply", data.placeholder !== undefined ?
                String(data.placeholder) : "Reply")

        const hints = {}
        if (data.image !== undefined && data.image !== "") {
            let image = String(data.image)
            if (image.indexOf("://") === -1)
                image = "file://" + image
            hints["image-path"] = image
        }
        if (data.transient)
            hints["transient"] = true
        if (data.resident)
            hints["resident"] = true
        if (data.urgency !== undefined)
            hints["urgency"] = Number(data.urgency)
        if (data.desktopEntry !== undefined &&
                data.desktopEntry !== "")
            hints["desktop-entry"] = String(data.desktopEntry)

        Quickshell.execDetached([
            "gdbus", "call", "--session",
            "--dest", "org.freedesktop.Notifications",
            "--object-path", "/org/freedesktop/Notifications",
            "--method", "org.freedesktop.Notifications.Notify",
            _gvariantString(app),
            String(replaceId),
            _gvariantString(icon),
            _gvariantString(title),
            _gvariantString(body),
            _gvariantStringList(actions),
            _gvariantHintMap(hints),
            String(timeout)
        ])
    }

    // GVariant text form of a string
    function _gvariantString(value) {
        const escaped = String(value)
            .replace(/\\/g, "\\\\")
            .replace(/"/g, '\\"')
        return '"' + escaped + '"'
    }

    // GVariant text form of an as
    function _gvariantStringList(list) {
        const quoted = []
        for (let i = 0; i < list.length; i++)
            quoted.push(_gvariantString(list[i]))
        return "[" + quoted.join(",") + "]"
    }

    // GVariant text form of an a{sv}
    function _gvariantHintMap(map) {
        const parts = []
        const keys = Object.keys(map)
        for (let i = 0; i < keys.length; i++) {
            const value = map[keys[i]]
            const text = typeof value === "string" ?
                _gvariantString(value) : String(value)
            parts.push(_gvariantString(keys[i]) + ": <" + text + ">")
        }
        return "{" + parts.join(", ") + "}"
    }
}
