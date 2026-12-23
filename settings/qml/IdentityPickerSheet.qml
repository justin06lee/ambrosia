import QtQuick
import Ambrosia

// System Identity Picker sheet, pixel-matched to macOS 27.3
// Collaboration.framework CBIdentityPicker.nib (357×266 pt).
Rectangle {
    id: root

    implicitWidth: 357
    implicitHeight: 266
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string searchText: ""
    property bool canSelect: false

    signal newPersonClicked()
    signal cancelClicked()
    signal selectClicked()

    readonly property color paneBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowPill: dark ? "#292929" : "#f4f5f5"
    readonly property color sepTop: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color sepBot: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderInk: dark ? "#a6a5a5" : "#828282"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#616060" : "#b8b8b8"

    // Top search pill (outer border 1pt outside 215,8 134×24 -> 214,7 136×26, radius 13)
    Rectangle {
        x: 214; y: 7; width: 136; height: 26; radius: 13
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        Canvas {
            id: searchLens
            x: 8; y: 6.5; width: 14; height: 14
            property color ink: root.placeholderInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"
                ctx.beginPath(); ctx.arc(5.5, 5.5, 4.1, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(8.7, 8.7); ctx.lineTo(12.2, 12.2); ctx.stroke()
            }
        }
        Text {
            visible: root.searchText.length === 0
            x: 25; anchors.verticalCenter: parent.verticalCenter
            text: "Search"; color: root.placeholderInk; font.family: Theme.uiFont; font.pixelSize: 13
        }
        TextInput {
            x: 25; y: 0; width: parent.width - 34; height: parent.height
            text: root.searchText; color: root.dark ? "#e5e5e5" : "#2c2c2c"
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.searchText = text
        }
    }

    // Top separator (0,39.5 357×1)
    Rectangle { x: 0; y: 39.5; width: 357; height: 1; color: root.sepTop }

    // Left category pane (0,41 128×159) + Right identity list pane (129,41 228×159)
    Rectangle { x: 0; y: 41; width: 128; height: 159.5; color: root.paneBg }
    Rectangle {
        x: 129; y: 41; width: 228; height: 159.5; color: root.paneBg; clip: true
        Repeater {
            model: [24, 62, 100, 138]
            Rectangle {
                x: 10; y: modelData; width: 208; height: 19; radius: 6
                color: root.rowPill
            }
        }
    }

    // Bottom separator (0,200.5 357×1)
    Rectangle { x: 0; y: 200.5; width: 357; height: 0.5; color: root.dark ? "#393939" : "#e5e5e5" }
    Rectangle { x: 0; y: 201; width: 357; height: 0.5; color: root.sepBot }

    // Footer buttons
    Rectangle {
        x: 20; y: 222; width: 96.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "New Person"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.newPersonClicked() }
    }
    Rectangle {
        x: 165; y: 222; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 257; y: 222; width: 80; height: 24; radius: 6
        color: root.canSelect ? root.ctrlFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "Select"
            color: root.canSelect ? root.ctrlInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
        }
        MouseArea { enabled: root.canSelect; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectClicked() }
    }
}
