import QtQuick
import Ambrosia

// VoiceOver Utility Verbosity — Text tab pane (Verbosity-TextTab.nib, 683x445).
// Pixel-matched against macOS 27.3 Golden Gate VoiceOver Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 683
    implicitHeight: 445
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string tabTitle: "Text"
    property bool showSelectedTabLabel: true

    property var rows: [
        { label: "Punctuation:",                        options: ["All", "Some", "None"], index: 0 },
        { label: "Repeated punctuation:",               options: ["First 2 Times", "All", "Count", "Once"], index: 0 },
        { label: "Repeated spaces:",                    options: ["Do Nothing", "Count", "Speak"], index: 0 },
        { label: "Line Indentation:",                   options: ["Do Nothing", "Speak", "Play Tone"], index: 0 },
        { label: "While typing speak:",                 options: ["Characters", "Words", "Characters and Words", "Nothing"], index: 0 },
        { label: "When moving the cursor:",             options: ["Speak text to the right of the cursor", "Speak text the cursor passes"], index: 0 },
        { label: "When text attributes change:",        options: ["Do Nothing", "Speak", "Play Tone"], index: 0 },
        { label: "When encountering a misspelled word:", options: ["Do Nothing", "Speak", "Play Tone", "Change Pitch"], index: 0 },
        { label: "When encountering a link/attachment:", options: ["Speak", "Play Tone", "Do Nothing"], index: 0 },
        { label: "Read numbers as:",                    options: ["Words", "Digits"], index: 0 },
        { label: "When reading a capital letter:",      options: ["Change Pitch", "Speak Cap", "Play Tone", "Do Nothing"], index: 0 },
        { label: "When deleting text:",                 options: ["Change Pitch", "Speak", "Play Tone", "Do Nothing"], index: 0 }
    ]

    signal optionChanged(int rowIndex, int optionIndex, string value)

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color boxBorder: dk ? "#454343" : "#ececec"
    readonly property color boxBorderInner: dk ? "#363434" : "#f4f4f4"
    readonly property color boxFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color segTrack: dk ? "#353333" : "#ebebeb"
    readonly property color segActive: dk ? "#242222" : "#ffffff"
    readonly property color popFill: dk ? "#3b3939" : "#e4e4e4"
    readonly property color popPressed: dk ? "#4c4b4b" : "#d6d6d6"
    readonly property color textPrimary: dk ? "#fafafa" : "#060606"
    readonly property color textControl: dk ? "#e1e1e1" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Tab box (x=20..663, y=35..425, 2-px nested rim)
    Rectangle {
        x: 20
        y: 35
        width: 643
        height: 390
        radius: 6
        color: root.boxBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 5.5
            color: root.boxBorderInner

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 5
                color: root.boxFill
            }
        }
    }

    // Top single-tab pill (x=315, y=23.5, w=53.5, h=24)
    Rectangle {
        x: 315
        y: 23.5
        width: 53.5
        height: 24
        radius: 6
        color: root.segTrack

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 5
            color: root.segActive
        }

        Text {
            visible: root.showSelectedTabLabel
            anchors.centerIn: parent
            text: root.tabTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }
    }

    // 12 Verbosity dropdown rows (y=57 + 32*i)
    Repeater {
        model: root.rows.length

        Item {
            readonly property var row: root.rows[index]
            readonly property real rowY: 57 + index * 32

            Text {
                x: 79
                y: rowY + 4
                width: 252
                height: 16
                text: row.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.textPrimary
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 339
                y: rowY
                width: 263.5
                height: 24
                radius: 6
                color: rowMa.pressed ? root.popPressed : root.popFill

                Text {
                    x: 11
                    width: parent.width - 28
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.options[row.index] || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.textControl
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }

                Canvas {
                    x: parent.width - 19
                    y: 6.5
                    width: 11
                    height: 11
                    property bool dark: root.dk
                    onDarkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                        ctx.lineWidth = 1.45
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                        ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                        ctx.stroke()
                    }
                }

                MouseArea {
                    id: rowMa
                    anchors.fill: parent
                    onClicked: {
                        var copy = root.rows.slice()
                        var item = Object.assign({}, copy[index])
                        item.index = (item.index + 1) % item.options.length
                        copy[index] = item
                        root.rows = copy
                        root.optionChanged(index, item.index, item.options[item.index])
                    }
                }
            }
        }
    }
}
