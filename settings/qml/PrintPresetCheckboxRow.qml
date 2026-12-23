import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingUI.bundle/PMPresetCheckboxItem.nib (414x16).
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 16
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string presetName: "<name>"
    property bool checked: false
    signal toggled(bool value)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color boxOff: dark ? "#393838" : "#e6e6e6"
    readonly property color boxOn: dark ? "#434141" : "#dbdbdb"
    readonly property color inkControl: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: checkCanvas.requestPaint()
    onCheckedChanged: checkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 0; y: 0; width: 16; height: 16; radius: 4
        color: root.checked ? root.boxOn : root.boxOff

        Canvas {
            id: checkCanvas
            anchors.fill: parent
            visible: root.checked
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.inkControl.toString()
                ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 22; y: 0; width: 386; height: 16
        text: root.presetName
        color: root.inkControl
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.checked = !root.checked
            root.toggled(root.checked)
        }
    }
}
