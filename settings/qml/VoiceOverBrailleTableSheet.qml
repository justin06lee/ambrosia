import QtQuick
import Ambrosia

// VoiceOver Braille Table Selection sheet, pixel-matched to macOS 26
// VoiceOver Utility Braille-TableSelectionSheet.nib (562×373 pt).
Rectangle {
    id: root

    implicitWidth: 562
    implicitHeight: 373
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string searchText: ""
    property bool canAdd: false

    signal cancelClicked()
    signal addClicked()

    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderInk: Theme.dark ? "#7a7a7a" : "#8b8b8b"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#6a6a6a" : "#9c9c9c"

    // Left language list (20,20 175×284)
    Rectangle {
        x: 20; y: 20; width: 175; height: 284
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
    }

    // Right braille tables list (213,20 329×285)
    Rectangle {
        x: 213; y: 20; width: 329; height: 285
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
    }

    // Rounded search field pill (outer border 1pt outside 20,329 173×24 -> 19,328 175×26, radius 13)
    Rectangle {
        x: 19; y: 328; width: 175; height: 26; radius: 13
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder

        // Magnifying glass glyph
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

    Rectangle {
        x: 398; y: 329; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 476; y: 329; width: 66; height: 24; radius: 6
        color: root.canAdd ? root.ctrlFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "Add"
            color: root.canAdd ? root.ctrlInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        }
        MouseArea { enabled: root.canAdd; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
    }
}
