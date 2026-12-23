import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 738
    implicitHeight: 240
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int symbolLevel: 1
    property int fractionLevel: 3
    property int exponentLevel: 3
    property int limitLevel: 1
    property bool variablesInItalic: false

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color trackLeft: dark ? "#5a5959" : "#c0c0c0"
    readonly property color trackRight: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color tickCol: dark ? "#5e5d5d" : "#b8b8b8"
    readonly property color cbOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cbOn: dark ? "#484646" : "#d5d5d5"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Card 1: Default Font & Size (20, 22, 457x120)
    Text {
        x: 31; y: 10
        text: "Default Font & Size"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 20; y: 22; width: 457; height: 120; radius: 10
        color: root.cardBg
    }

    // Card 2: Relative Sizes (489, 22, 229x120)
    Text {
        x: 500; y: 10
        text: "Relative Sizes"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 489; y: 22; width: 229; height: 120; radius: 10
        color: root.cardBg

        Repeater {
            model: [
                { label: "Symbol:",   prop: "symbolLevel" },
                { label: "Fraction:", prop: "fractionLevel" },
                { label: "Exponent:", prop: "exponentLevel" },
                { label: "Limit:",    prop: "limitLevel" }
            ]

            Item {
                id: rowItem
                x: 0
                y: 4 + index * 31
                width: 229
                height: 22

                readonly property int lvl: root[modelData.prop]
                readonly property real knobX: 85 + 4 + lvl * 24 - 5

                Text {
                    x: 18
                    y: 4
                    width: 60
                    horizontalAlignment: Text.AlignRight
                    text: modelData.label
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    renderType: Text.QtRendering
                }

                // Track (card x=85 -> pane x=574, w=130, h=4, y=7.5 -> pane y=33.5)
                Rectangle {
                    x: 85; y: 7.5; width: 130; height: 4; radius: 2
                    color: root.trackRight
                }
                Rectangle {
                    x: 85; y: 7.5; width: Math.max(4, (rowItem.knobX - 85) + 5); height: 4; radius: 2
                    color: root.trackLeft
                }

                // 6 ticks at card x = 89, 113, 137, 161, 185, 209
                Repeater {
                    model: 6
                    Rectangle {
                        x: 88 + index * 24
                        y: 15
                        width: 2
                        height: 2
                        radius: 1
                        color: root.tickCol
                    }
                }

                // Vertical pill knob (10x18, r=5)
                Rectangle {
                    x: rowItem.knobX
                    y: 1
                    width: 10
                    height: 18
                    radius: 5
                    color: "#ffffff"
                    border.width: root.dark ? 0 : 0.5
                    border.color: "#d4d4d4"
                }

                MouseArea {
                    x: 85; y: 0; width: 130; height: 22
                    cursorShape: Qt.PointingHandCursor
                    function setFromX(mx) {
                        var idx = Math.max(0, Math.min(5, Math.round((mx - 4) / 24.0)))
                        root[modelData.prop] = idx
                    }
                    onPressed: function(mouse) { setFromX(mouse.x) }
                    onPositionChanged: function(mouse) { if (pressed) setFromX(mouse.x) }
                }
            }
        }
    }

    // Card 3: Miscellaneous (20, 164, 698x56)
    Text {
        x: 31; y: 152
        text: "Miscellaneous"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 20; y: 164; width: 698; height: 56; radius: 10
        color: root.cardBg

        Item {
            x: 14; y: 20; width: 150; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: root.variablesInItalic ? root.cbOn : root.cbOff
                Canvas {
                    id: italicTick; anchors.fill: parent; visible: root.variablesInItalic
                    onPaint: {
                        var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = root.cbTick; ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.1); ctx.lineTo(11.9, 5.0); ctx.stroke()
                    }
                }
            }
            Text {
                x: 23; y: 0; height: 16; verticalAlignment: Text.AlignVCenter
                text: "Variables in Italic"
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.QtRendering
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: { root.variablesInItalic = !root.variablesInItalic; italicTick.requestPaint() }
            }
        }
    }

    onDarkChanged: italicTick.requestPaint()
}
