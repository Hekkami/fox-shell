import QtQuick
import Quickshell

QtObject {
    id: root

    property string query: ""

    readonly property var results: {
        const rawApps = DesktopEntries.applications.values || [];
        const q = root.query.trim().toLowerCase();

        const filtered = rawApps.filter(app => {
            if (!app || !app.name)
                return false;
            if (q === "")
                return true;

            const name = app.name.toLowerCase();
            const desc = (app.comment || app.genericName || "").toLowerCase();
            return name.includes(q) || desc.includes(q);
        });

        filtered.sort((a, b) => {
            if (q !== "") {
                const aStarts = a.name.toLowerCase().startsWith(q);
                const bStarts = b.name.toLowerCase().startsWith(q);
                if (aStarts && !bStarts)
                    return -1;
                if (!aStarts && bStarts)
                    return 1;
            }
            return a.name.localeCompare(b.name);
        });

        return filtered.slice(0, 30).map(app => ({
                    name: app.name,
                    subtitle: app.comment || app.genericName || "",
                    icon: app.icon || "application-x-executable",
                    entry: app
                }));
    }

    function activate(item) {
        if (!item || !item.entry)
            return;
        item.entry.execute();
    }
}
