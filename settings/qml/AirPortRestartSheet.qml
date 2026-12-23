import QtQuick
import Ambrosia

// AirPort Utility Restart Base Station confirmation sheet (RestartBaseStationViewController, 508x141).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app (RestartBaseStationViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 508
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool suppressWarning: true

    signal cancelled()
    signal continueClicked(bool suppressWarning)

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color defaultBtnFill: dark ? "#353333" : "#ebebeb"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: dark ? "#424141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 86
        y: 20
        width: 404
        wrapMode: Text.WordWrap
        text: "The device and its network services will be temporarily\nunavailable. Are you sure you want to continue?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Item {
        x: 20
        y: 101
        width: 215
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.suppressWarning ? root.checkActiveFill : root.checkFill
            Canvas {
                id: tick
                visible: root.suppressWarning
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.checkGlyph
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.4, 8.4)
                    ctx.lineTo(6.9, 11.1)
                    ctx.lineTo(11.6, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { tick.requestPaint() }
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Do not show this warning again"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.suppressWarning = !root.suppressWarning }
    }

    Rectangle {
        x: 319
        y: 97
        width: 78.5
        height: 24
        radius: 7
        color: root.defaultBtnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 409.5
        y: 97
        width: 78.5
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked(root.suppressWarning) }
    }
}
