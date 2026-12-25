import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Profiles -> Keyboard pane
// (TTAppPreferences.nib -> Profiles -> Keyboard, 433x444).
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 444

    property bool dark: Theme.dark
    property string optionAsMeta: "Both Option keys"
    property bool shiftReturnMeta: true
    property bool scrollAlternateScreen: true

    signal addKeyClicked()
    signal removeKeyClicked()
    signal editKeyClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlMark: dark ? "#e3e2e2" : "#212121"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color hdrRule: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#323232" : "#e8e8e8"
    readonly property color hdrDiv: dark ? "#444444" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color sqBorder: dark ? "#5b5959" : "#b4b4b4"
    readonly property color sqSeam: dark ? "#848383" : "#b4b4b4"
    readonly property color sqInk: dark ? "#e3e2e2" : "#2a2a2a"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SmallCheck: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.ctrlOn : root.ctrlOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.ctrlMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(5.9, 9.8)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    // Headered zebra table well (17, 6, 399x296)
    Rectangle {
        x: 17; y: 6; width: 399; height: 296
        color: root.tableBorder
        Item {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            clip: true

            // Header bar (27 pt tall -> y=7..33 global)
            Rectangle {
                x: 0; y: 0; width: parent.width; height: 27
                color: root.rowEven
                Text {
                    x: 10; y: 0; height: 27
                    text: "Key"
                    color: root.textPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                    font.variableAxes: ({ "opsz": 11 })
                }
                Rectangle {
                    x: 139; y: 6; width: 1; height: 15
                    color: root.hdrDiv
                }
                Text {
                    x: 154; y: 0; height: 27
                    text: "Action"
                    color: root.textPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                    font.variableAxes: ({ "opsz": 11 })
                }
            }
            // Header bottom rule (y=34 global -> local y=27) + 0.5pt sub-rule
            Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrRule }
            Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.hdrSubRule }

            // Zebra rows (rowHeight=16 starting at local y=28)
            Item {
                x: 0; y: 28; width: parent.width; height: parent.height - 28
                clip: true
                Repeater {
                    model: 17
                    Rectangle {
                        x: 0; y: index * 16; width: parent.width; height: 16
                        color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                    }
                }
                // Re-draw 0.5pt sub-rule cleanly on top of row 0 top half-pixel
                Rectangle { x: 0; y: 0; width: parent.width; height: 0.5; color: root.hdrSubRule }
            }
        }
    }

    // SmallSquare + / - / Edit bar at (17, 310) 69x20
    Rectangle {
        x: 17; y: 310; width: 69; height: 20
        color: root.sqBorder
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            gradient: Gradient {
                GradientStop { position: 0.00; color: root.dark ? "#454343" : "#fafafa" }
                GradientStop { position: 0.14; color: root.dark ? "#444242" : "#fafafa" }
                GradientStop { position: 0.30; color: root.dark ? "#434141" : "#f9f9f9" }
                GradientStop { position: 0.50; color: root.dark ? "#413f3f" : "#f7f7f7" }
                GradientStop { position: 0.72; color: root.dark ? "#3f3e3e" : "#f6f6f6" }
                GradientStop { position: 1.00; color: root.dark ? "#3f3d3d" : "#f5f5f5" }
            }
        }
        Rectangle { x: 21; y: 1; width: 1; height: 18; color: root.sqSeam }
        Rectangle { x: 42; y: 1; width: 1; height: 18; color: root.sqSeam }
        // Plus
        Rectangle { x: 6.5; y: 9.5; width: 9; height: 1; color: root.sqInk }
        Rectangle { x: 10.5; y: 5.5; width: 1; height: 9; color: root.sqInk }
        // Minus
        Rectangle { x: 27.5; y: 9.5; width: 9; height: 1; color: root.sqInk }
        // Edit
        Text {
            x: 43; y: 0; width: 25; height: 20
            text: "Edit"
            color: root.sqInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { x: 0; y: 0; width: 21; height: 20; onClicked: root.addKeyClicked() }
        MouseArea { x: 22; y: 0; width: 20; height: 20; onClicked: root.removeKeyClicked() }
        MouseArea { x: 43; y: 0; width: 26; height: 20; onClicked: root.editKeyClicked() }
    }

    Text {
        x: 17; y: 338; width: 111; height: 14
        text: "Use Option as Meta:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Rectangle {
        x: 132; y: 335; width: 130.5; height: 20; radius: 5
        color: optMa.pressed ? root.btnPressed : root.btnBg
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            text: root.optionAsMeta
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        Canvas {
            x: parent.width - 15; y: 4; width: 9; height: 12
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.4)
                ctx.lineTo(4.5, 1.8)
                ctx.lineTo(7.2, 4.4)
                ctx.moveTo(1.8, 7.6)
                ctx.lineTo(4.5, 10.2)
                ctx.lineTo(7.2, 7.6)
                ctx.stroke()
            }
        }
        MouseArea { id: optMa; anchors.fill: parent }
    }

    SmallCheck {
        x: 17; y: 363; width: 200
        checked: root.shiftReturnMeta
        label: "Shift Return sends Meta Return"
        onToggled: root.shiftReturnMeta = !root.shiftReturnMeta
    }

    SmallCheck {
        x: 17; y: 383; width: 155
        checked: root.scrollAlternateScreen
        label: "Scroll alternate screen"
        onToggled: root.scrollAlternateScreen = !root.scrollAlternateScreen
    }

    Text {
        x: 35; y: 405; width: 347; height: 22
        text: "While the alternate screen is displayed, send input instead of scrolling the terminal view; press the Fn or Shift key to scroll the view."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 9
        wrapMode: Text.WordWrap
        lineHeight: 11
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 9 })
    }

    // Help (?) circular button
    Rectangle {
        x: 394; y: 414; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea { id: helpMa; anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
