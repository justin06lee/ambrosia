// QuartzOpenGlInfoPane.qml — Quartz Composer OpenGL Info extensions inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCOpenGLInfoUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var extensionRows: []

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color tblBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color tblHdrBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblHdrBottom: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color tblHdrSep: dark ? "#444444" : "#e5e5e5"
    readonly property color tblRowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblRowOdd: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color signInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Table (20, 20, 260x178)
    Item {
        x: 20; y: 20; width: 260; height: 178
        Rectangle { anchors.fill: parent; color: root.tblBorder }
        Item {
            x: 1; y: 1; width: 258; height: 176
            clip: true

            Rectangle {
                x: 0; y: 0; width: 258; height: 27
                color: root.tblHdrBg
                Text {
                    x: 10; y: 7
                    text: "OpenGL Extensions"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: root.labelBold
                }
                Rectangle { x: 256; y: 6.5; width: 1; height: 15; color: root.tblHdrSep }
            }
            Rectangle { x: 0; y: 27; width: 258; height: 1; color: root.tblHdrBottom }

            Column {
                x: 0; y: 28; width: 258
                Repeater {
                    model: 10
                    delegate: Rectangle {
                        required property int index
                        width: 258
                        height: index < 9 ? 16 : 4
                        color: (index % 2 === 0) ? root.tblRowEven : root.tblRowOdd
                    }
                }
            }
            Rectangle {
                x: 0; y: 28; width: 258; height: 0.5
                color: root.dark ? "#323232" : "#e8e8e8"
            }
        }
    }

    // Combined + / - smallSquare pair (20, 206, 35x16)
    Item {
        x: 20; y: 206; width: 35; height: 16
        Canvas {
            id: glPmBg
            anchors.fill: parent
            Connections {
                target: root
                function onDarkChanged() { glPmBg.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                const w = width, h = height
                ctx.clearRect(0, 0, w, h)
                const rows = root.dark ? [
                    "#5b5959","#5b5959","#454343","#454343","#454343","#454343","#444242","#444242",
                    "#444242","#444242","#434141","#434141","#424040","#424040","#424040","#424040",
                    "#413f3f","#413f3f","#413f3f","#403f3f","#3f3e3e","#3f3e3e","#3f3e3e","#3f3e3e",
                    "#3f3e3e","#3f3d3d","#3f3d3d","#3f3d3d","#3f3d3d","#3f3d3d","#5b5959","#5b5959"
                ] : [
                    "#b4b4b4","#b4b4b4","#fafafa","#fafafa","#fafafa","#fafafa","#fafafa","#f9f9f9",
                    "#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f8f8f8","#f8f8f8","#f8f8f8","#f8f8f8",
                    "#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7","#f6f6f6","#f6f6f6","#f6f6f6",
                    "#f6f6f6","#f5f5f5","#f5f5f5","#f5f5f5","#f5f5f5","#f5f5f5","#b4b4b4","#b4b4b4"
                ]
                for (let i = 0; i < rows.length; i++) {
                    ctx.fillStyle = rows[i]
                    ctx.fillRect(0, i * 0.5, w, 0.5)
                }
                ctx.fillStyle = root.dark ? "#5b5959" : "#b4b4b4"
                ctx.fillRect(0, 0, 1, h)
                ctx.fillRect(w - 1, 0, 1, h)
                ctx.fillStyle = root.dark ? "#848383" : "#b4b4b4"
                ctx.fillRect(17, 0, 1, h)
            }
        }
        Rectangle { x: 5.5; y: 7.25; width: 7; height: 1.5; color: root.signInk }
        Rectangle { x: 8.25; y: 4.5; width: 1.5; height: 7; color: root.signInk }
        Rectangle { x: 24; y: 7.25; width: 4; height: 1.5; color: root.signInk }

        MouseArea {
            x: 0; y: 0; width: 17; height: 16
            onClicked: {
                const next = root.extensionRows.slice()
                next.push("GL_ARB_extension_" + (next.length + 1))
                root.extensionRows = next
            }
        }
        MouseArea {
            x: 18; y: 0; width: 17; height: 16
            onClicked: {
                if (root.extensionRows.length > 0) {
                    const next = root.extensionRows.slice()
                    next.pop()
                    root.extensionRows = next
                }
            }
        }
    }
}
