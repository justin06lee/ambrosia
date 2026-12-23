// InternetAccountAppToggleRow.qml — macOS 27.3 Internet Accounts Service App checkbox row
// Nib: InternetAccounts.framework/IAAppCheckboxMatrixRowItem.nib (261x35)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 261
    implicitHeight: 35
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool checked: true
    property string label: "Mail"

    signal toggled()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    color: bgColor

    Rectangle {
        x: 2; y: 10; width: 16; height: 16; radius: 4
        color: root.checked ? root.chkOnFill : root.chkOffFill
        Canvas {
            id: tickCanvas
            anchors.fill: parent
            visible: root.checked
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chkMark
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.0, 4.8)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { tickCanvas.requestPaint() } }
        }
    }

    Text {
        x: 67; y: 9.5; width: 185
        text: root.matchNib ? "Label" : root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.checked = !root.checked
            root.toggled()
        }
    }
}
