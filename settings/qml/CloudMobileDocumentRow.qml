import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/MMMobileDocumentsRow.nib (488x40).
Item {
    id: root
    implicitWidth: 488
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property bool checked: true
    property string labelText: "Label"
    signal toggled(bool value)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkMarkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    onDarkChanged: checkCanvas.requestPaint()
    onCheckedChanged: checkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 11; y: 12; width: 16; height: 16; radius: 4
        color: root.checked ? root.checkOnFill : root.checkOffFill

        Canvas {
            id: checkCanvas
            anchors.fill: parent
            visible: root.checked
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.checkMarkInk
                ctx.lineWidth = 1.85
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.3)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.2, 4.7)
                ctx.stroke()
            }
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

    Text {
        x: 68; y: 13; width: 340; height: 16
        text: root.labelText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
