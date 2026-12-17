import QtQuick
import Ambrosia

// System Identity Picker sheet, pixel-matched to macOS 26
// Collaboration.framework CBIdentityPicker.nib (357×266 pt).
Rectangle {
    id: root

    implicitWidth: 357
    implicitHeight: 266
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string searchText: ""
    property bool canSelect: false

    signal newPersonClicked()
    signal cancelClicked()
    signal selectClicked()

    readonly property color paneBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowPill: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color sepTop: Theme.dark ? "#393939" : "#dddddd"
    readonly property color sepBot: Theme.dark ? "#393939" : "#dddddd"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderInk: Theme.dark ? "#7a7a7a" : "#8b8b8b"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#6a6a6a" : "#9c9c9c"

    // Top search pill (outer border 1pt outside 215,8 134×24 -> 214,7 136×26, radius 13)
    Rectangle {
        x: 214; y: 7; width: 136; height: 26; radius: 13
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        Canvas {
            x: 8; y: 6.5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.placeholderInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"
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
            text: root.searchText; color: Theme.dark ? "#fafafa" : "#060606"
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
    Rectangle { x: 0; y: 200.5; width: 357; height: 1; color: root.sepBot }

    // Footer buttons
    Rectangle {
        x: 20; y: 222; width: 96.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "New Person"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.newPersonClicked() }
    }
    Rectangle {
        x: 165; y: 222; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 257; y: 222; width: 80; height: 24; radius: 6
        color: root.canSelect ? root.ctrlFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "Select"
            color: root.canSelect ? root.ctrlInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        }
        MouseArea { enabled: root.canSelect; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectClicked() }
    }
}
