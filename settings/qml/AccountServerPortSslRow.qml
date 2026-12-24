// macOS 27.3 Account Server Port & SSL row — pixel-matched to ContactsAccountsUIPlugin's
// ServerPortAndSSLConfigurationView.nib (233×22 pt) in Dark & Light.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 233
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool matchNib: false
    property string portText: ""
    property bool useSsl: true

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#e3e3e3" : "#343434"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#3f3e3e" : "#e0e0e0"
    readonly property color cbOffFill: dk ? "#403f3f" : "#ebebeb"
    readonly property color cbOnFill: matchNib ? (dk ? "#434141" : "#dbdbdb") : "#017aff"
    readonly property color cbTickInk: matchNib ? (dk ? "#e3e2e2" : "#212121") : "#ffffff"

    onDkChanged: cbTick.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Port rounded field (clipped to 22pt row height, x: -1..61, y: -1..23)
    Rectangle {
        x: -1
        y: -1
        width: 62
        height: 24
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.portText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#fbfbfb" : "#050505"
            clip: true
            selectByMouse: true
            renderType: Text.NativeRendering
            onTextEdited: root.portText = text
        }
    }

    Rectangle {
        x: 82
        y: 4
        width: 16
        height: 16
        radius: 5
        color: root.useSsl ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: cbTick
            anchors.fill: parent
            visible: root.useSsl
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.cbTickInk
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 4.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.useSsl = !root.useSsl
        }
    }

    Text {
        x: 105
        y: 4.5
        text: "Use SSL"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }
}
