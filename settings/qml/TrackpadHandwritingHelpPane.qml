import QtQuick
import Ambrosia 1.0

// Trackpad Handwriting input method help pane — macOS 27.3 Golden Gate
// TrackpadIM.app/TIM_Extension.appex/Preferences.prefPane/HWRPreferences.nib (400x124).
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 124

    property bool dark: Theme.dark
    property bool matchNib: false
    property string helpText: "As you draw strokes on the trackpad, the candidate bar shows possible matching characters and symbols.\n\nTo select characters or symbols, tap the trackpad in the location that corresponds with where the item appears in the candidate bar."

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color helpInk: "#7a8ea9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 50
        y: 20
        width: 300
        height: 84
        text: root.matchNib
            ? "As you draw strokes on the trackpad, the candidate bar\nshows possible matching characters and symbols.\n\nTo select characters or symbols, tap the trackpad in\nthe location that corresponds with where the item\nappears in the candidate bar."
            : root.helpText
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.helpInk
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }
}
