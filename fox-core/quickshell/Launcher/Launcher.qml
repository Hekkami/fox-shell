import QtQuick
import "../components"
import "./providers"
import "./components"

PickerPanel {
    id: root

    provider: AppProvider {}
    placeholder: "Search for apps..."

    delegate: Component {
        ResultRow {
            width: ListView.view.width
            itemData: modelData
            selected: index === root.selectedIndex
            onHovered: root.select(index)
            onClicked: root.activateIndex(index)
        }
    }
}
