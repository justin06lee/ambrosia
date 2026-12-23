import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app MultilingualDictationController.nib (450x276)
// Dictation language list editor with add/remove segmented control.
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 276
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property real listWidth: 2
    property var items: []

    signal addClicked()
    signal removeClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellEdge: dark ? "#363636" : "#e4e4e4"
    readonly property color wellInner: dark ? "#2b2b2b" : "#f0f0f0"
    readonly property color segFill: dark ? "#353333" : "#ebebeb"
    readonly property color segPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"
    readonly property color segGlyph: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // List well (0, 5, listWidth x 220 — collapses to 2pt nib baseline when listWidth == 2)
    Item {
        x: 0
        y: 5
        width: root.listWidth
        height: 220

        Rectangle {
            visible: root.listWidth <= 2
            anchors.fill: parent
            color: root.wellInner
            border.width: 0.5
            border.color: root.wellEdge
        }
        Rectangle {
            visible: root.listWidth > 2
            anchors.fill: parent
            color: root.wellBg
            border.width: 1
            border.color: root.wellEdge
        }
    }

    // Add / Remove segmented control (3, 232, 49x24, r=6)
    Rectangle {
        x: 3
        y: 232
        width: 49
        height: 24
        radius: 6
        color: root.segFill

        // Left '+' segment
        Rectangle {
            x: 0
            y: 0
            width: 24.5
            height: parent.height
            radius: 6
            color: addMa.pressed ? root.segPressed : "transparent"

            Canvas {
                id: plusIcon
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.segGlyph
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(12.25, 7.0)
                    ctx.lineTo(12.25, 16.0)
                    ctx.moveTo(7.75, 11.5)
                    ctx.lineTo(16.75, 11.5)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { plusIcon.requestPaint() }
                }
            }

            MouseArea {
                id: addMa
                anchors.fill: parent
                onClicked: root.addClicked()
            }
        }

        // Center divider (x2=55..56 => x=27.5 global => local x=24.5)
        Rectangle {
            x: 24.5
            y: 5
            width: 1
            height: 14
            color: root.segDiv
        }

        // Right '−' segment
        Rectangle {
            x: 24.5
            y: 0
            width: 24.5
            height: parent.height
            radius: 6
            color: remMa.pressed ? root.segPressed : "transparent"

            Canvas {
                id: minusIcon
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.segGlyph
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(7.75, 11.5)
                    ctx.lineTo(16.75, 11.5)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { minusIcon.requestPaint() }
                }
            }

            MouseArea {
                id: remMa
                anchors.fill: parent
                onClicked: root.removeClicked()
            }
        }
    }
}
