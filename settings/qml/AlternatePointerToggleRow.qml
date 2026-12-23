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
        color: root.dk ? "#242222" : "#ffffff"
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
                ? (root.dk ? "#424141" : "#dbdbdb")
                : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: altTick
                anchors.fill: parent
                visible: root.alternatePointerEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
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
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        radius: 7
        color: optMa.pressed ? (root.dk ? "#4a4949" : "#dcdcdc") : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Options..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e5e5e5" : "#303030"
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
        text: "Allows a switch or facial expression to be used in place\nof mouse buttons or pointer actions like left-click and\nright-click."
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
        lineHeightMode: Text.FixedHeight
        lineHeight: 13
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
