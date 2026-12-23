import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string passcode: ""
    property string helpText: "Enter Screen Time Passcode"
    property bool showHelpText: !matchNib

    signal passcodeCompleted(string code)
    signal forgotPasscodeRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: dark ? "#adadad" : "#6e6e6e"

    width: 300
    height: 155
    implicitWidth: 300
    implicitHeight: 155

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // 4 recessed STPasscodeField digit wells (x = 68 + i*43, y = 22, w = 35, h = 42)
    Repeater {
        model: 4
        Item {
            id: well
            x: 68 + index * 43
            y: 22
            width: 35
            height: 42

            // Outer recessed groove border & soft inner top/side shadow matching macOS 27.3 STPasscodeField
            Canvas {
                anchors.fill: parent
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    if (isDark) {
                        // Fill (inner well 0.5pt inset)
                        ctx.beginPath()
                        ctx.roundedRect(0.5, 0.5, width - 1.0, height - 1.0, 3.5, 3.5)
                        ctx.fillStyle = "#2f2d2d"
                        ctx.fill()

                        // Top subtle inner shadow bands
                        ctx.fillStyle = "#2c2a2a"
                        ctx.fillRect(2.0, 1.0, width - 4.0, 0.5)
                        ctx.fillStyle = "#2d2b2b"
                        ctx.fillRect(2.0, 1.5, width - 4.0, 0.5)
                        ctx.fillStyle = "#2e2c2c"
                        ctx.fillRect(2.0, 2.0, width - 4.0, 0.5)

                        // Bottom inner highlight shelf
                        ctx.fillStyle = "#3f3e3e"
                        ctx.fillRect(2.0, height - 1.5, width - 4.0, 0.5)

                        // Sides border (0.5pt)
                        ctx.strokeStyle = "#383737"
                        ctx.lineWidth = 0.5
                        ctx.beginPath()
                        ctx.roundedRect(0.75, 0.75, width - 1.5, height - 1.5, 3.5, 3.5)
                        ctx.stroke()

                        // Top rim (0.5pt)
                        ctx.fillStyle = "#3e3d3d"
                        ctx.fillRect(3.0, 0.5, width - 6.0, 0.5)

                        // Bottom specular catch-light (0.5pt)
                        ctx.fillStyle = "#5b5959"
                        ctx.fillRect(2.5, height - 1.0, width - 5.0, 0.5)
                    } else {
                        // Outer white interior
                        ctx.beginPath()
                        ctx.roundedRect(0.25, 0.25, width - 0.5, height - 0.5, 4.0, 4.0)
                        ctx.fillStyle = "#ffffff"
                        ctx.fill()

                        // Soft inner inset shadow gradient (top + sides + bottom)
                        ctx.beginPath()
                        ctx.roundedRect(0.75, 0.75, width - 1.5, height - 1.5, 3.5, 3.5)
                        ctx.strokeStyle = "#dadada"
                        ctx.lineWidth = 0.6
                        ctx.stroke()

                        ctx.beginPath()
                        ctx.roundedRect(1.25, 1.25, width - 2.5, height - 2.5, 3.0, 3.0)
                        ctx.strokeStyle = "#ececec"
                        ctx.lineWidth = 0.6
                        ctx.stroke()

                        ctx.beginPath()
                        ctx.roundedRect(1.75, 1.75, width - 3.5, height - 3.5, 2.5, 2.5)
                        ctx.strokeStyle = "#f9f9f9"
                        ctx.lineWidth = 0.6
                        ctx.stroke()

                        // Top darker inner bevel
                        ctx.fillStyle = "#c2c2c2"
                        ctx.fillRect(2.5, 0.5, width - 5.0, 0.5)
                        ctx.fillStyle = "#dadada"
                        ctx.fillRect(2.5, 1.0, width - 5.0, 0.5)

                        // Outer crisp recessed frame
                        ctx.beginPath()
                        ctx.roundedRect(0.25, 0.25, width - 0.5, height - 0.5, 4.0, 4.0)
                        ctx.strokeStyle = "#9d9d9d"
                        ctx.lineWidth = 0.6
                        ctx.stroke()

                        // Darker top edge & softer bottom edge
                        ctx.fillStyle = "#848484"
                        ctx.fillRect(3.0, 0.0, width - 6.0, 0.5)
                        ctx.fillStyle = "#b1b1b1"
                        ctx.fillRect(3.0, height - 0.5, width - 6.0, 0.5)
                    }
                }
            }

            // Filled passcode bullet when entered interactively
            Rectangle {
                visible: index < root.passcode.length
                anchors.centerIn: parent
                width: 10
                height: 10
                radius: 5
                color: root.primaryInk
            }
        }
    }

    // Optional live helper text (hidden in matchNib to match nib default)
    Text {
        visible: root.showHelpText
        x: 3
        y: 76
        width: 294
        horizontalAlignment: Text.AlignHCenter
        text: root.helpText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryInk
    }

    // Hidden interactive keyboard sink
    TextInput {
        anchors.fill: parent
        opacity: 0
        maximumLength: 4
        validator: RegularExpressionValidator { regularExpression: /[0-9]{0,4}/ }
        text: root.passcode
        onTextEdited: {
            root.passcode = text
            if (text.length === 4) root.passcodeCompleted(text)
        }
    }
}
