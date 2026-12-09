import QtQuick
import Quickshell
import Quickshell.Services.Mpris

QtObject {
    id: root

    property MprisPlayer defaultPlayer: Mpris.players.values[0]
    readonly property real pos: defaultPlayer.position / defaultPlayer.length
    readonly property string playerName: defaultPlayer.desktopEntry
    property string playbackState: defaultPlayer.playbackState
    readonly property string artist: defaultPlayer.trackArtist || "Unknown artist"
    readonly property string trackTitle: defaultPlayer.trackTitle || "Unknown track"
    readonly property string albumName: defaultPlayer.trackAlbum || "Unknown album"
    readonly property string albumArtist: defaultPlayer.trackAlbumArtist || "Unknown artist"
    readonly property string albumArtUrl: defaultPlayer.trackArtUrl

    readonly property string canControl: defaultPlayer.canControl
    readonly property string canPlay: defaultPlayer.canPlay
    readonly property string canPause: defaultPlayer.canPause
    readonly property string canGoNext: defaultPlayer.canGoNext
    readonly property string canGoPrevious: defaultPlayer.canGoPrevious
    readonly property string canSeek: defaultPlayer.canSeek

    function setStatus(v) {
        if (!defaultPlayer) {
            return false
        } else {
            defaultPlayer.playbackState = v
        }
    }

    function prev() {
        defaultPlayer.previous();
    }

    function next() {
        defaultPlayer.next();
    }
}