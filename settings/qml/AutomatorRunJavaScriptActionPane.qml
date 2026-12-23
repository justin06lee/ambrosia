import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string scriptSource: ""
    property bool running: false

    signal runClicked()
    signal stopClicked()
    signal compileClicked()

    implicitWidth: 416
    implicitHeight: 180
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnDisFill: root.dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisInk: root.dark ? "#6d6d6d" : "#b4b4b4"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color gutterFill: root.dark ? "#242222" : "#ffffff"
    readonly property color splitterDot: root.dark ? "#4b4a4a" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Play button
    Rectangle {
        x: 10; y: 10; width: 37; height: 24; radius: 6
        color: root.btnFill
        Canvas {
            anchors.fill: parent
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = ink
                ctx.beginPath()
                ctx.moveTo(11.5, 5.0)
                ctx.lineTo(25.5, 12.0)
                ctx.lineTo(11.5, 19.0)
                ctx.closePath()
                ctx.fill()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.runClicked() }
    }

    // Stop button (disabled by default)
    Rectangle {
        x: 53; y: 10; width: 37; height: 24; radius: 6
        color: root.running ? root.btnFill : root.btnDisFill
        Rectangle {
            x: 11.5; y: 5; width: 14; height: 14
            color: root.running ? root.btnInk : root.btnDisInk
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.running
            onClicked: root.stopClicked()
        }
    }

    // Build / Compile hammer button (original Ambrosia vector glyph)
    Rectangle {
        x: 96; y: 10; width: 37; height: 24; radius: 6
        color: root.btnFill
        Canvas {
            anchors.fill: parent
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = ink
                ctx.strokeStyle = ink
                ctx.lineCap = "butt"
                // Diagonal handle
                ctx.lineWidth = 2.6
                ctx.beginPath()
                ctx.moveTo(13.0, 18.6)
                ctx.lineTo(20.6, 8.8)
                ctx.stroke()
                // Hammer head
                ctx.beginPath()
                ctx.moveTo(15.2, 6.2)
                ctx.quadraticCurveTo(19.0, 5.0, 22.8, 7.2)
                ctx.lineTo(25.4, 9.6)
                ctx.lineTo(23.6, 11.5)
                ctx.lineTo(21.2, 9.4)
                ctx.lineTo(19.4, 8.3)
                ctx.lineTo(15.2, 6.2)
                ctx.closePath()
                ctx.fill()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.compileClicked() }
    }

    // Script editor scroll well
    Item {
        x: 10; y: 44; width: 396; height: 117

        Rectangle { x: 1; y: 1; width: 377; height: 115; color: root.wellFill }
        Rectangle { x: 378; y: 1; width: 17; height: 115; color: root.gutterFill }

        TextEdit {
            x: 4; y: 4; width: 371; height: 109
            text: root.scriptSource
            onTextChanged: root.scriptSource = text
            color: root.primaryText
            font.family: Theme.monoFont
            font.pixelSize: 12
            wrapMode: TextEdit.Wrap
            renderType: Text.NativeRendering
            clip: true
        }

        Rectangle { x: 0; y: 0; width: 396; height: 1; color: root.wellBorder }
        Rectangle { x: 0; y: 1; width: 1; height: 115; color: root.wellBorder }
        Rectangle { x: 395; y: 1; width: 1; height: 115; color: root.wellBorder }
        Rectangle { x: 0; y: 116; width: 396; height: 1; color: root.wellBorder }
    }

    // Bottom split-view dimple handle
    Rectangle {
        x: 205.5; y: 163; width: 5; height: 5; radius: 2.5
        color: root.splitterDot
    }
}
