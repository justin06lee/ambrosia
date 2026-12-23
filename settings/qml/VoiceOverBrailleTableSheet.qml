import QtQuick
import Ambrosia

// VoiceOver Braille Table Selection sheet, pixel-matched to macOS 27.3
// VoiceOver Utility Braille-TableSelectionSheet.nib (562×373 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 562
    implicitHeight: 373
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string searchText: ""
    property bool canAdd: false

    signal cancelClicked()
    signal addClicked()

    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderInk: dark ? "#9e9e9e" : "#777777"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#616060" : "#b6b6b6"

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
            id: searchIcon
            x: 8; y: 6.5; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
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
            text: root.searchText; color: root.dark ? "#fafafa" : "#060606"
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
