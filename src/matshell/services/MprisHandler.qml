import QtQuick
import Quickshell.Services.Mpris

Item {
    id: root
    property MprisPlayer activePlayer: null
    property var seen: ({})

    Timer {
        interval: 500
        repeat: true
        running: true

        onTriggered: {
            var players = Mpris.players.values;
            for (var i = 0; i < players.length; i++) {
                var p = players[i];
                var sig = p.trackTitle + "|" + p.playbackState + "|" + p.trackArtUrl;
                var key = p.dbusName;
                if (root.seen[key] === undefined) {
                    root.seen[key] = sig;
                } else if (root.seen[key] !== sig) {
                    root.seen[key] = sig;
                    root.activePlayer = p;
                    root.artRevision++;
                }
            }
        }
    }

    readonly property MprisPlayer defaultPlayer: {
        if (root.activePlayer &&
            Mpris.players.values.includes(root.activePlayer))
            return root.activePlayer;
        return Mpris.players.values.length > 0 ?
            Mpris.players.values[0] : null;
    }
    readonly property bool hasPlayer: Mpris.players.values.length > 0
    property int artRevision: 0

    readonly property string artSource:
        root.albumArtUrl ?
        root.albumArtUrl + "?rev=" + root.artRevision : ""

    readonly property real pos:
        root.defaultPlayer && root.defaultPlayer.length > 0 ?
        root.defaultPlayer.position / root.defaultPlayer.length : 0
    readonly property string playerName:
        root.defaultPlayer ? root.defaultPlayer.desktopEntry : ""
    property string playbackState:
        root.defaultPlayer ? root.defaultPlayer.playbackState : ""
    readonly property string artist:
        root.defaultPlayer ? root.defaultPlayer.trackArtist || "Unknown artist" : "Unknown artist"
    readonly property string trackTitle:
        root.defaultPlayer ? root.defaultPlayer.trackTitle || "Unknown track" : "Unknown track"
    readonly property string albumName:
        root.defaultPlayer ? root.defaultPlayer.trackAlbum || "Unknown album" : "Unknown album"
    readonly property string albumArtist:
        root.defaultPlayer ? root.defaultPlayer.trackAlbumArtist || "Unknown artist" : "Unknown artist"
    readonly property string albumArtUrl:
        root.defaultPlayer ? root.defaultPlayer.trackArtUrl : ""

    readonly property bool canControl:
        root.defaultPlayer ? root.defaultPlayer.canControl : false
    readonly property bool canPlay:
        root.defaultPlayer ? root.defaultPlayer.canPlay : false
    readonly property bool canPause:
        root.defaultPlayer ? root.defaultPlayer.canPause : false
    readonly property bool canGoNext:
        root.defaultPlayer ? root.defaultPlayer.canGoNext : false
    readonly property bool canGoPrevious:
        root.defaultPlayer ? root.defaultPlayer.canGoPrevious : false
    readonly property bool canSeek:
        root.defaultPlayer ? root.defaultPlayer.canSeek : false

    function setStatus(v) {
        if (!root.defaultPlayer)
            return false;
        root.defaultPlayer.playbackState = v;
        return true;
    }

    function prev() {
        if (root.defaultPlayer)
            root.defaultPlayer.previous();
    }

    function next() {
        if (root.defaultPlayer)
            root.defaultPlayer.next();
    }

    function toggle() {
        if (root.defaultPlayer)
            root.defaultPlayer.togglePlaying();
    }

    function seek(seconds) {
        if (root.defaultPlayer)
            root.defaultPlayer.position = seconds;
    }
}
