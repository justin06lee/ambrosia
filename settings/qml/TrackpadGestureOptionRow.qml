// macOS 27.3 Trackpad Gesture configuration row (PreferencePanesSupport NGestureRow).
// Pixel-matched against macOS 27.3 NGestureRow (373×163 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 373
    implicitHeight: 163
    width: implicitWidth
    height: implicitHeight

    property string groupTitle: "Four Fingers"
    property string gestureTitle: "Swipe"
    property string gestureDetail: "Bottom Right Corner"
    property bool checked: true

    signal optionsRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color chkTextColor: dark ? "#dedddd" : "#272727"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color chkFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: chkCanvas.requestPaint()
    onCheckedChanged: chkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 54
        y: 34
        text: root.groupTitle
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    // Gesture checkbox (x:62 y:97 w:16 h:16)
    Rectangle {
        x: 62
        y: 97
        width: 16
        height: 16
        radius: 4
        color: root.checked ? root.chkFill : root.chkUnchecked

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                if (!root.checked) return
                ctx.strokeStyle = root.chkMark.toString()
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.8, 8.2)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.2, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.checked = !root.checked
        }
    }

    Text {
        x: 85
        y: 88
        text: root.gestureTitle
        color: root.chkTextColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        MouseArea { anchors.fill: parent; onClicked: root.checked = !root.checked }
    }

    Text {
        x: 93
        y: 104
        text: root.gestureDetail
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Options... button (x:240.5 y:98 w:78 h:24)
    Rectangle {
        x: 240.5
        y: 98
        width: 78
        height: 24
        radius: 6
        color: optArea.pressed ? (root.dark ? "#434141" : "#dcdcdc") : root.btnFill

        Text { anchors.centerIn: parent; text: "Options..."; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: optArea; anchors.fill: parent; onClicked: root.optionsRequested() }
    }
}
