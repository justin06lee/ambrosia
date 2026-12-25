import QtQuick
import Ambrosia

// Preview older-version coaching banner bar (macOS 27.3 PVOriginalVersionCoachingBanner, 1024x31).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "An older version of this document is available."
    property string detailText: "Received from Alex, Today"

    signal openClicked()
    signal dismissed()

    implicitWidth: 1024
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: root.dark ? "#d4d4d4" : "#404040"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color closeInk: root.dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 10
        y: 7.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 317
        y: 9.5
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Received from %@, %@" : root.detailText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Open button (x=942, y=5.5, w=48.5, h=20)
    Rectangle {
        x: 942
        y: 5.5
        width: 48.5
        height: 20
        radius: 5
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Open"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openClicked()
        }
    }

    // Dismiss X button (x=1000.5, y=8.5, w=14, h=13)
    Canvas {
        x: 1000.5
        y: 8.5
        width: 14
        height: 13
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.closeInk
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(3.0, 2.5); ctx.lineTo(11.0, 10.5)
            ctx.moveTo(11.0, 2.5); ctx.lineTo(3.0, 10.5)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismissed()
        }
    }
}
