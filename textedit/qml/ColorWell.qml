import QtQuick
import Ambrosia
import TextEditor

// A color well of the format bar: the color in use on a rounded square, and
// the colors to choose from under it when pressed. A highlighter's well
// (`marker`) shows an A on its color, struck through in red when there is
// none.
Rectangle {
    id: well

    property color shown: "white"
    // The color as the document has it: "" for none.
    property string current: ""
    property var colors: []
    property bool marker: false
    readonly property bool none: marker && current === ""
    signal chosen(string color)

    width: Look.control + 1
    height: Look.control + 1
    radius: Look.controlRadius
    color: none ? Look.page : shown
    border.width: well.activeFocus ? 2 : (well.marker || Theme.increaseContrast || Theme.showBorders ? 1 : 0)
    border.color: well.activeFocus ? Theme.accent.bg
        : (Theme.increaseContrast || Theme.showBorders)
            ? (Look.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.32))
            : (Look.dark ? "#404040" : "#e8e8e8")
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: well.marker ? qsTr("Highlight Color") : qsTr("Text Color")
    Keys.onSpacePressed: (event) => { popup.visible ? popup.close() : popup.openUnder(well); event.accepted = true; }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } popup.visible ? popup.close() : popup.openUnder(well); event.accepted = true; }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } popup.visible ? popup.close() : popup.openUnder(well); event.accepted = true; }
    Keys.onDownPressed: (event) => { if (!popup.visible) popup.openUnder(well); event.accepted = true; }

    Text {
        visible: well.marker
        anchors.centerIn: parent
        text: "A"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: 400
        color: well.none ? (Look.dark ? "#8b8a89" : "#6c6c6c") : "#1c1c1c"
        renderType: Text.NativeRendering
    }
    Rectangle {
        visible: well.none
        anchors.centerIn: parent
        width: 17
        height: 1.1
        rotation: -45
        color: "#e2433a"
        antialiasing: true
    }
    MouseArea {
        anchors.fill: parent
        onPressed: popup.visible ? popup.close() : popup.openUnder(well)
    }
    ColorPopup {
        id: popup
        colors: well.colors
        current: well.current
        columns: well.marker ? well.colors.length : 8
        onChosen: (color) => well.chosen(color)
    }
}
