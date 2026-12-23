import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 338
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool contactsOnly: true

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbTickInk: dark ? "#e3e2e2" : "#212121"

    onDarkChanged: cbTick.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 20
        y: 7
        width: 16
        height: 16
        radius: 5
        color: root.contactsOnly ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: cbTick
            anchors.fill: parent
            visible: root.contactsOnly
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
            onClicked: root.contactsOnly = !root.contactsOnly
        }
    }

    Text {
        x: 42.5
        y: 7.5
        text: "Show Only Requests from Contacts"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }
}
