// macOS 27.3 Golden Gate Accessibility Alternate Pointer Actions toggle row — pixel-matched to
// AccessibilitySettingsExtension PointerControl-view-369x79 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 369
    implicitHeight: 79
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool alternatePointerEnabled: false

    signal toggled(bool enabled)
    signal optionsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Checkbox + Enable alternate pointer actions
    Item {
        x: 20
        y: 7
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.alternatePointerEnabled
                ? "#017aff"
                : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: altTick
                anchors.fill: parent
                visible: root.alternatePointerEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(12.1, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onAlternatePointerEnabledChanged() { altTick.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Enable alternate pointer actions"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.alternatePointerEnabled = !root.alternatePointerEnabled
                root.toggled(root.alternatePointerEnabled)
            }
        }
    }

    // Options... button
    Rectangle {
        x: 267
        y: 3
        width: 82
        height: 24
        radius: 6
        color: optMa.pressed ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Options..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: optMa
            anchors.fill: parent
            onClicked: root.optionsRequested()
        }
    }

    // Helper subtitle
    Text {
        x: 38
        y: 31
        width: 310
        text: "Allows a switch or facial expression to be used in place\nof mouse buttons or pointer actions like left-click and\nright-click."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
