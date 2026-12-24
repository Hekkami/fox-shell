pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var player: {
        const all = Mpris.players.values;
        const playing = all.find(p => p.isPlaying);
        return playing ?? all[0] ?? null;
    }

    readonly property bool hasPlayer: player !== null
    readonly property bool isPlaying: player !== null && player.isPlaying
    readonly property string title: player ? player.trackTitle : ""
    readonly property string artist: player ? player.trackArtist : ""
    readonly property string playerName: player ? player.identity : ""

    function playPause(): void {
        if (player && player.canTogglePlaying) {
            player.togglePlaying();
        }
    }

    function nextTrack(): void {
        if (player && player.canGoNext) {
            player.next();
        }
    }

    function previousTrack(): void {
        if (player && player.canGoPrevious) {
            player.previous();
        }
    }
}
