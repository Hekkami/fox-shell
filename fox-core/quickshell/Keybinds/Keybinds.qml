import QtQuick
import "../components"
import "./components"
import "./services"

PickerPanel {
    id: root

    provider: KeybindService {}
    placeholder: "Search keybindings..."
    emptyText: "No keybindings with a description"
    hint: "Esc to close"

    delegate: Component {
        KeyRow {
            width: ListView.view.width
            itemData: modelData
            selected: index === root.selectedIndex
            onHovered: root.select(index)
            onClicked: root.activateIndex(index)
        }
    }
}
