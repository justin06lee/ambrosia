// macOS 26 Accessibility Pointer Control Mouse Keys toggle row — pixel-matched to
// AccessibilitySettingsExtension PointerControl-view-369x65 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 369
    implicitHeight: 65
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property bool mouseKeysEnabled: false

    signal toggled(bool enabled)
    signal optionsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Checkbox + Enable Mouse Keys
    Item {
        x: 20
        y: 7
        width: 220
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.mouseKeysEnabled
                ? Theme.accent
                : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: mkTick
                anchors.fill: parent
                visible: root.mouseKeysEnabled
                onPaint: {
                    var ctx = getContext("2d")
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
                    function onMouseKeysEnabledChanged() { mkTick.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Enable Mouse Keys"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.mouseKeysEnabled = !root.mouseKeysEnabled
                root.toggled(root.mouseKeysEnabled)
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
        color: optMa.pressed ? (root.dk ? "#3e3e3e" : "#d5d5d5") : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Options..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        y: 31.5
        width: 310
        text: "Allows the pointer to be controlled using the keyboard\nkeys or number pad."
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
        lineHeightMode: Text.FixedHeight
        lineHeight: 13
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
