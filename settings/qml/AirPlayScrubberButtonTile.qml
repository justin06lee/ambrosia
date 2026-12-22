import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: com.apple.DFRSystemExtra.AirPlay.xpc ButtonTemplateScrubber.nib (82x32).
// Touch Bar AirPlay scrubber action button template centered inside a 32pt track slot.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string buttonTitle: matchNib ? "Button" : "AirPlay"

    signal clicked()

    implicitWidth: 82
    implicitHeight: 32

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 0
        y: 4
        width: root.width
        height: 24
        radius: 6
        color: ma.pressed ? root.ctrlPressed : root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: root.buttonTitle
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: root.clicked()
        }
    }
}
