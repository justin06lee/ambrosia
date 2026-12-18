// GrapherColorListPane.qml — macOS 26 Grapher Color List editor window
// Nib: Grapher.app/ColorList-win-420x324 (420x324)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 324
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string blending: "Linear"
    property var blendingModes: ["Linear", "Chromatic", "Inverse Chromatic"]
    signal reverseClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"

    // Color list table well
    Rectangle {
        x: 10; y: 10; width: 400; height: 117
        color: "#ffffff"
        border.width: 1
        border.color: root.wellBorder

        Text {
            visible: !Theme.dark
            x: 11; y: 1; width: 340; height: 27
            text: "Predefined Gradients"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: "#000000"
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            visible: !Theme.dark
            x: 358; y: 7; width: 1; height: 16
            color: "#e5e5e5"
        }

        Rectangle {
            visible: !Theme.dark
            x: 1; y: 28; width: 398; height: 1
            color: "#e5e5e5"
        }
    }

    Text {
        x: 8; y: 228; width: 61; height: 16
        text: "Blending:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 71; y: 224; width: 170; height: 24; radius: 6
        color: root.btnFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: parent.height
            text: root.blending
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: blendChev
            x: parent.width - 17; y: 6; width: 10; height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
            Connections {
                target: Theme
                function onDarkChanged() { blendChev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                var idx = (root.blendingModes.indexOf(root.blending) + 1) % root.blendingModes.length
                root.blending = root.blendingModes[idx]
            }
        }
    }

    Rectangle {
        x: 332; y: 224; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Reverse"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.reverseClicked()
        }
    }
}
