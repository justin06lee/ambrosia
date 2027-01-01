import QtQuick
import Ambrosia

// Finder search scope bar, pixel-matched to macOS 27.3 Finder's
// SearchScopeSlice.nib (476×32 pt).
Rectangle {
    id: root

    implicitWidth: 476
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: embedded ? (dark ? "#272423" : "#ffffff") : (dark ? "#242222" : "#ffffff")

    property bool dark: Theme.dark
    property bool embedded: false
    property string scopeLabel: "Generic Scope Radio Button"
    property bool scopeSelected: false
    // Optional multi-scope list [{ scope, name, shown }]; when empty, renders single scopeLabel
    property var scopes: []
    property string currentScope: "computer"
    property bool showSave: true
    property bool showAdd: true
    property bool addActive: false
    property string saveLabel: "Save"

    signal scopeClicked()
    signal scopeSelectedId(string scope)
    signal saveClicked()
    signal addCriterionClicked()

    readonly property color headingInk: dark ? "#d9d8d8" : "#383838"
    readonly property color scopeInk: scopeSelected
        ? (dark ? "#fafafa" : "#060606")
        : (dark ? "#9c9c9c" : "#767676")
    readonly property color pillFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color pillInk: dark ? "#e5e5e5" : "#262626"

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 10
        y: 9; height: 15
        text: qsTr("Search:")
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Standalone single-scope mode (pixel-matched nib layout)
    Rectangle {
        visible: !Array.isArray(root.scopes) || root.scopes.length === 0
        anchors.left: parent.left
        anchors.leftMargin: 60.5
        y: 6
        width: Math.max(48, Math.min(root.width - 150.5, scopeText.implicitWidth + 12))
        height: 20; radius: 5
        color: root.scopeSelected ? root.pillFill : "transparent"

        Text {
            id: scopeText
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
            text: root.scopeLabel
            color: root.scopeInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.scopeClicked()
        }
    }

    // Multi-scope mode (This Computer / “Folder”)
    Row {
        visible: Array.isArray(root.scopes) && root.scopes.length > 0
        anchors.left: parent.left
        anchors.leftMargin: 60.5
        y: 6
        height: 20
        spacing: 6
        Repeater {
            model: root.scopes
            Rectangle {
                id: sPill
                required property var modelData
                readonly property bool chosen: root.currentScope === modelData.scope
                objectName: "searchScopePill_" + modelData.scope
                visible: modelData.shown !== false
                width: sLbl.implicitWidth + 16
                height: 20; radius: 5
                color: chosen ? root.pillFill : "transparent"
                border.width: (Theme.increaseContrast || Theme.showBorders) && chosen ? 1 : 0
                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.24)
                activeFocusOnTab: visible
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.name
                Accessible.checked: chosen
                Keys.onSpacePressed: (event) => { root.scopeSelectedId(sPill.modelData.scope); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.scopeSelectedId(sPill.modelData.scope); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.scopeSelectedId(sPill.modelData.scope); event.accepted = true; }

                Text {
                    id: sLbl
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: sPill.modelData.name
                    color: sPill.chosen ? (root.dark ? "#fafafa" : "#060606") : (root.dark ? "#9c9c9c" : "#767676")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.variableAxes: ({ "opsz": 12 })
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.scopeSelectedId(sPill.modelData.scope)
                }
            }
        }
    }

    // "Save" pill button (x=width-91, y=6, w=50, h=20, r=6)
    Rectangle {
        id: saveBtn
        objectName: "searchScopeSaveBtn"
        visible: root.showSave
        anchors.right: parent.right
        anchors.rightMargin: root.showAdd ? 41 : 12
        y: 6; width: 50; height: 20; radius: 6
        color: saveMa.pressed ? Theme.accent.bg : root.pillFill
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Save Search")
        Keys.onSpacePressed: (event) => { root.saveClicked(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.saveClicked(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.saveClicked(); event.accepted = true; }
        Rectangle {
            visible: saveBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -2
            radius: 8
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 0.5
            anchors.verticalCenterOffset: 0.5
            text: root.saveLabel
            color: saveMa.pressed ? Theme.accent.fg : root.pillInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: saveMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.saveClicked()
        }
    }

    // "+" add-criterion pill button flush beside Save (x=width-41, y=6, w=30, h=20, r=6)
    Rectangle {
        id: plusBtn
        objectName: "searchScopeAddBtn"
        visible: root.showAdd
        anchors.right: parent.right
        anchors.rightMargin: 11
        y: 6; width: 30; height: 20; radius: 6
        color: root.addActive ? Theme.accent.bg : root.pillFill
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: root.addActive ? qsTr("Hide Search Criterion") : qsTr("Add Search Criterion")
        Keys.onSpacePressed: (event) => { root.addCriterionClicked(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.addCriterionClicked(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.addCriterionClicked(); event.accepted = true; }
        Rectangle {
            visible: plusBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -2
            radius: 8
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }

        // Crisp 9×9 pt '+' (or '−' when open) centered at (15, 10)
        Rectangle {
            x: 10.5; y: 9.4; width: 9; height: 1.25
            color: root.addActive ? "#ffffff" : root.pillInk
        }
        Rectangle {
            visible: !root.addActive
            x: 14.4; y: 5.5; width: 1.25; height: 9
            color: root.pillInk
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addCriterionClicked()
        }
    }
}
