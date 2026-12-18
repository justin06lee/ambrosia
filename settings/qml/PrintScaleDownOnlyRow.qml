// macOS 26 Print Dialog Scale Down Only sub-option row — pixel-matched to
// PMPaperHandling-view-478x30-5 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool checked: false
    property bool controlEnabled: false

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color trackOff: controlEnabled ? (dark ? "#343434" : "#dedede") : (dark ? "#292929" : "#e9e9e9")
    readonly property color trackOn: dark ? "#3e3e3e" : "#d4d4d4"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 28
        y: 7
        width: 180
        height: 16
        text: "Scale Down Only"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 430
        y: 7
        width: 36
        height: 16
        radius: 8
        color: root.checked ? root.trackOn : root.trackOff

        Rectangle {
            x: root.checked ? 14 : 2
            y: 1
            width: 20
            height: 14
            radius: 7
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.checked = !root.checked
        }
    }
}
