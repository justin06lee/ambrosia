import QtQuick
import Ambrosia

// Screen Sharing Display preferences pane (DisplayPreferencesModule, 389x180).
// Pixel-matched against macOS 27.3 Screen Sharing.app (DisplayPreferencesModule.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 389
    implicitHeight: 180
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool matchNib: false
    property int displayMode: 1  // 0 = Scale to fit, 1 = Show full size
    property int scrollMode: 1   // 0 = edge, 1 = continuous, 2 = scrollbars only

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnText: dark ? "#e3e3e3" : "#242424"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: matchNib ? (dark ? "#3e3e3e" : "#d4d4d4") : "#017aff"
    readonly property color checkGlyph: matchNib ? (dark ? "#e3e2e2" : "#212121") : "#ffffff"

    component RadioRow: Item {
        id: row
        property bool checked: false
        property string label: ""
        signal picked()
        width: 260
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: row.checked ? root.checkActiveFill : root.checkFill

            Rectangle {
                visible: row.checked
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: row.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnText
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: row.picked() }
    }

    Text {
        x: 15
        y: 11.5
        width: 287.5
        text: "When viewing a computer with a larger screen:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelText
        renderType: Text.NativeRendering
    }

    RadioRow {
        x: 28; y: 47
        checked: root.displayMode === 0
        label: "Scale to fit available space"
        onPicked: root.displayMode = 0
    }
    RadioRow {
        x: 28; y: 65
        checked: root.displayMode === 1
        label: "Show full size"
        onPicked: root.displayMode = 1
    }

    Text {
        x: 15
        y: 89.5
        width: 110
        text: "Scroll the screen:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelText
        renderType: Text.NativeRendering
    }

    RadioRow {
        x: 28; y: 113
        checked: root.scrollMode === 0
        label: "When the cursor reaches an edge"
        onPicked: root.scrollMode = 0
    }
    RadioRow {
        x: 28; y: 131
        checked: root.scrollMode === 1
        label: "Continuously with the cursor"
        onPicked: root.scrollMode = 1
    }
    RadioRow {
        x: 28; y: 149
        checked: root.scrollMode === 2
        label: "Only when the scroll bars are adjusted"
        onPicked: root.scrollMode = 2
    }
}
