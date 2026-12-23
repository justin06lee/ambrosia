// AirPort Assistant Wi-Fi Network Selector Row (macOS 27.3 Golden Gate StepByStepNSViewController_ExtendWiredOrWireless, 636x30)
// 636x30 pt Wi-Fi Network label + 228pt popup selector pill.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string selectedNetwork: ""

    signal menuRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color pillColor: dark ? "#353333" : "#ebebeb"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color fgColor: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: chevCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 155
        y: 6.5
        text: "Wi-Fi Network:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    Rectangle {
        x: 247; y: 4; width: 228; height: 24; radius: 5
        color: root.pillColor

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedNetwork
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 17; y: 6.5; width: 10; height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.fgColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.2); ctx.lineTo(5.0, 1.4); ctx.lineTo(8.0, 4.2)
                ctx.moveTo(2.0, 7.0); ctx.lineTo(5.0, 9.8); ctx.lineTo(8.0, 7.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.menuRequested()
        }
    }
}
