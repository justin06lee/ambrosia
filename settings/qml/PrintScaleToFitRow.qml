// macOS 27.3 Print Dialog Scale to Fit Paper Size row — pixel-matched to
// PMPaperHandling-view-478x30-3 in Dark & Light modes at 2x Retina.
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#ffffff" : "#000000"
    readonly property color trackOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackOn: dark ? "#4c4b4b" : "#e2e2e2"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 7
        width: 200
        height: 16
        text: "Scale to Fit Paper Size"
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
            x: root.checked ? 13.5 : 1.5
            y: 1.5
            width: 21
            height: 13
            radius: 6.5
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.checked = !root.checked
        }
    }
}
