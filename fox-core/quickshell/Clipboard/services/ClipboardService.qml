import QtQuick
import Quickshell.Io

Item {
    id: root

    property string query: ""
    property var entries: []

    readonly property var results: {
        const q = root.query.trim().toLowerCase();
        const list = q === "" ? root.entries : root.entries.filter(entry => entry.preview.toLowerCase().includes(q));
        return list.slice(0, 50);
    }

    readonly property var imagePattern: /^\[\[ binary data .+ (png|jpe?g|webp|bmp|gif|tiff?) (\d+x\d+) \]\]$/

    function parse(raw) {
        const out = [];
        for (const line of raw.split("\n")) {
            const tab = line.indexOf("\t");
            if (tab < 1) {
                continue;
            }
            const preview = line.slice(tab + 1);
            const image = root.imagePattern.exec(preview);
            out.push({
                id: line.slice(0, tab),
                raw: line,
                preview: preview,
                isImage: image !== null,
                imageInfo: image ? `${image[1]} ${image[2]}` : ""
            });
        }
        return out;
    }

    function refresh() {
        if (!listProc.running) {
            listProc.running = true;
        }
    }

    function activate(entry) {
        run("cliphist decode \"$1\" | wl-copy", entry.id);
    }

    function activateAlternate(entry) {
        if (!entry.isImage) {
            activate(entry);
            return;
        }
        const extension = entry.imageInfo.split(" ")[0].replace("jpeg", "jpg");
        run("dir=\"$XDG_RUNTIME_DIR/screenshots\"; mkdir -p \"$dir\"; file=\"$dir/clipboard-$1.$2\"; " + "cliphist decode \"$1\" >\"$file\" && printf 'copy\\nfile://%s' \"$file\" | wl-copy --type x-special/gnome-copied-files", entry.id, extension);
    }

    function remove(entry) {
        run("printf '%s\\n' \"$1\" | cliphist delete", entry.raw);
        root.entries = root.entries.filter(e => e.id !== entry.id);
    }

    function run(script, ...args) {
        actionProc.command = ["sh", "-c", script, "sh", ...args];
        actionProc.running = true;
    }

    Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = root.parse(text)
        }
    }

    Process {
        id: actionProc
    }
}
