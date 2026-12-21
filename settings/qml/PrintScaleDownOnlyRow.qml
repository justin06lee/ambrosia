// macOS 27.3 Print Dialog Scale Down Only sub-option row — pixel-matched to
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color trackOff: controlEnabled ? (dark ? "#393838" : "#e6e6e6") : (dark ? "#2f2d2d" : "#f2f2f2")
    readonly property color trackOn: dark ? "#434141" : "#dbdbdb"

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
