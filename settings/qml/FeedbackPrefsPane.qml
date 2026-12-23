import QtQuick
import Ambrosia

// Feedback Assistant Preferences pane (FBAPreferencesController, 505x150).
// Pixel-matched against macOS 27.3 Feedback Assistant.app (FBAPreferencesController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 505
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool mostRecentAtTop: true

    signal languageSettingsClicked()
    signal resetWarningsClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Text {
        x: 86
        y: 20.5
        width: 138
        horizontalAlignment: Text.AlignRight
        text: "Preferred Language:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 233
        y: 16
        width: 197.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Change in System Settings\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.languageSettingsClicked() }
    }

    Text {
        x: 86
        y: 49.5
        width: 138
        horizontalAlignment: Text.AlignRight
        text: "Viewing feedback:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Item {
        x: 233
        y: 49
        width: 198
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.mostRecentAtTop ? root.checkActiveFill : root.checkFill
            Canvas {
                id: prefChk
                anchors.fill: parent
                visible: root.mostRecentAtTop
                property color tickColor: root.checkGlyph
                onTickColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tickColor
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.0)
                    ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Show most recent at the top"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.mostRecentAtTop = !root.mostRecentAtTop }
    }

    Rectangle {
        x: 12
        y: 84.5
        width: 481
        height: 1
        color: root.sepColor
    }

    Text {
        x: 86
        y: 110.5
        width: 138
        horizontalAlignment: Text.AlignRight
        text: "Reset dialog warnings:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 233
        y: 106
        width: 117
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Reset warnings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.resetWarningsClicked() }
    }
}
