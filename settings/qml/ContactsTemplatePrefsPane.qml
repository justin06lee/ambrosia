// Contacts Template Preferences Pane (macOS 27.3 ABTemplatePreferencesModule.nib, 524×389 pt)
// 524x389 pt Contacts Template editor pane with top-left "Add Field" pull-down
// button and bottom-right circular Help button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 524
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal addFieldRequested()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnColor: dark ? "#353333" : "#ebebeb"
    readonly property color fgColor: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: chevCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Add Field pull-down pill (x=8, y=8, w=104.5, h=24, r=5)
    Rectangle {
        x: 8; y: 8; width: 104.5; height: 24; radius: 5
        color: root.btnColor

        Text {
            x: 12.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: "Add Field"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        Canvas {
            id: chevCanvas
            x: 86; y: 9; width: 10; height: 6
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.fgColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.75, 1.4)
                ctx.lineTo(5.0, 4.6)
                ctx.lineTo(8.25, 1.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addFieldRequested()
        }
    }

    // Bottom-right Help circle (x=492, y=354, 24x24)
    Rectangle {
        x: 492; y: 354; width: 24; height: 24; radius: 12
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
