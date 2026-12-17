// QuartzKeyboardPane.qml — Quartz Composer Keyboard keys inspector pane
// Nib: QuartzComposer.framework/QCKeyboardUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var keyRows: []

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblHdrBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblHdrBottom: dark ? "#383838" : "#e5e5e5"
    readonly property color tblHdrSep: dark ? "#424242" : "#e5e5e5"
    readonly property color tblRowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblRowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"
    readonly property color signInk: dark ? "#fbfbfb" : "#0b0b0b"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Table (20, 20, 260x178)
    Item {
        x: 20; y: 20; width: 260; height: 178

        Rectangle { anchors.fill: parent; color: root.tblBorder }
        Item {
            x: 1; y: 1; width: 258; height: 176
            clip: true

            // Header (27pt + 1pt bottom divider)
            Rectangle {
                x: 0; y: 0; width: 258; height: 27
                color: root.tblHdrBg
                Text {
                    x: 10; y: 7
                    text: "Keyboard Keys"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: root.labelBold
                }
                Rectangle {
                    x: 256; y: 6.5; width: 1; height: 15
                    color: root.tblHdrSep
                }
            }
            Rectangle {
                x: 0; y: 27; width: 258; height: 1
                color: root.tblHdrBottom
            }

            // Alternating 16pt rows (y=28..176 -> 9 rows of 16pt + 4pt)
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
                visible: root.dark
                x: 0; y: 28; width: 258; height: 0.5
                color: "#2e2e2e"
            }
        }
    }

    // Combined + / - smallSquare pair (20, 206, 35x16, shared center border at x=17)
    Item {
        x: 20; y: 206; width: 35; height: 16

        Canvas {
            id: pmBg
            anchors.fill: parent
            Connections {
                target: root
                function onDarkChanged() { pmBg.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                const w = width, h = height
                ctx.clearRect(0, 0, w, h)
                if (root.dark) {
                    ctx.fillStyle = "#565656"
                    ctx.fillRect(0, 0, w, h)
                    const bands = [
                        [1.0, 2.0, "#404040"],
                        [3.0, 2.0, "#3f3f3f"],
                        [5.0, 1.0, "#3e3e3e"],
                        [6.0, 2.0, "#3d3d3d"],
                        [8.0, 1.5, "#3c3c3c"],
                        [9.5, 0.5, "#3b3b3b"],
                        [10.0, 2.5, "#3a3a3a"],
                        [12.5, 2.5, "#393939"]
                    ]
                    for (let i = 0; i < bands.length; i++) {
                        ctx.fillStyle = bands[i][2]
                        ctx.fillRect(1, bands[i][0], 16, bands[i][1])
                        ctx.fillRect(18, bands[i][0], 16, bands[i][1])
                    }
                    ctx.fillStyle = "#808080"
                    ctx.fillRect(17, 1, 1, h - 2)
                } else {
                    ctx.fillStyle = "#b4b4b4"
                    ctx.fillRect(0, 0, w, h)
                    const bands = [
                        [1.0, 2.0, "#fafafa"],
                        [3.0, 3.5, "#f9f9f9"],
                        [6.5, 2.0, "#f8f8f8"],
                        [8.5, 1.5, "#f7f7f7"],
                        [10.0, 3.0, "#f6f6f6"],
                        [13.0, 2.0, "#f5f5f5"]
                    ]
                    for (let i = 0; i < bands.length; i++) {
                        ctx.fillStyle = bands[i][2]
                        ctx.fillRect(1, bands[i][0], 16, bands[i][1])
                        ctx.fillRect(18, bands[i][0], 16, bands[i][1])
                    }
                }
            }
        }

        // + glyph centered in left button (x=0..18)
        Rectangle { x: 5.5; y: 7.25; width: 7; height: 1.5; color: root.signInk }
        Rectangle { x: 8.25; y: 4.5; width: 1.5; height: 7; color: root.signInk }

        // - glyph centered in right button (x=17..35)
        Rectangle { x: 24; y: 7.25; width: 4; height: 1.5; color: root.signInk }

        MouseArea {
            x: 0; y: 0; width: 17; height: 16
            onClicked: {
                const next = root.keyRows.slice()
                next.push("Key " + (next.length + 1))
                root.keyRows = next
            }
        }
        MouseArea {
            x: 18; y: 0; width: 17; height: 16
            onClicked: {
                if (root.keyRows.length > 0) {
                    const next = root.keyRows.slice()
                    next.pop()
                    root.keyRows = next
                }
            }
        }
    }
}
