import QtQuick
import "../components"
import "./services"
import "./components"

PickerPanel {
    id: root

    provider: ClipboardService {}
    placeholder: "Search clipboard history..."
    emptyText: "Clipboard history is empty"
    hint: "Enter -> Copy   |   Shift+Enter -> As file   |   Del -> Remove   |   Esc -> Close"

    delegate: Component {

        ClipboardRow {
            width: ListView.view.width
            itemData: modelData
            selected: index === root.selectedIndex
            onHovered: root.select(index)
            onClicked: root.activateIndex(index)
        }
    }
}
