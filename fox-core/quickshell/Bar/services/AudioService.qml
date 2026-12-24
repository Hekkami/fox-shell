pragma Singleton

import Quickshell
import QtQuick
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    readonly property var sinks: devices(true)
    readonly property var sources: devices(false)

    function devices(wantSinks: bool): var {
        const all = Pipewire.nodes.values;
        return all.filter(n => n.audio && !n.isStream && n.isSink === wantSinks);
    }

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }

    function percentOf(node: var): int {
        if (!node || !node.audio) {
            return 0;
        }
        return Math.round(node.audio.volume * 100);
    }

    function isMuted(node: var): bool {
        return Boolean(node && node.audio && node.audio.muted);
    }

    function labelOf(node: var): string {
        if (!node) {
            return "";
        }
        const card = node.properties["device.id"];
        const port = node.properties["device.profile.description"];
        const sameCard = devices(node.isSink).filter(device => device.properties["device.id"] === card);
        const sharesCard = card && sameCard.length > 1;
        if (sharesCard && port) {
            return port;
        }
        return node.description || node.nickname || node.name;
    }

    function setVolume(node: var, percent: int): void {
        if (!node || !node.audio) {
            return;
        }
        node.audio.volume = Math.max(0, Math.min(100, percent)) / 100;
    }

    function changeVolume(node: var, delta: int): void {
        setVolume(node, percentOf(node) + delta);
    }

    function toggleMute(node: var): void {
        if (!node || !node.audio) {
            return;
        }
        node.audio.muted = !node.audio.muted;
    }

    function selectSink(node: var): void {
        Pipewire.preferredDefaultAudioSink = node;
    }

    function selectSource(node: var): void {
        Pipewire.preferredDefaultAudioSource = node;
    }
}
