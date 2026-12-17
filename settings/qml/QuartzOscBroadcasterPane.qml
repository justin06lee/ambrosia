// QuartzOscBroadcasterPane.qml — Quartz Composer OSC Sender inspector pane
// Nib: QuartzComposer.framework/QCOSCBroadcasterUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string ip0: ""
    property string ip1: ""
    property string ip2: ""
    property string ip3: ""
    property string portNumber: ""
    property string maxFrequency: ""
    property int argTypeIndex: 0
    property string argKey: ""
    property var oscArgs: []

    readonly property var argTypes: ["String", "Boolean", "Index", "Float", "Floats"]

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#252525" : "#eeeeee"
    readonly property color cardSep: dark ? "#404040" : "#d6d6d6"
    readonly property color cardPopupBg: dark ? "#363636" : "#dcdcdc"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#393939" : "#cacaca"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblHdrBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblHdrBottom: dark ? "#383838" : "#e5e5e5"
    readonly property color tblHdrSep: dark ? "#424242" : "#e5e5e5"
    readonly property color tblRowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblRowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"
    readonly property color labelText: dark ? "#dddddd" : "#262626"
    readonly property color dimNoteText: "#515151"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#262626"
    readonly property color signInk: dark ? "#fbfbfb" : "#0b0b0b"

    component OctetField: Rectangle {
        id: fld
        property string text: ""
        signal edited(string v)
        width: 32; height: 21; radius: 5
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: fld.text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: fld.edited(text)
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Card 1: OSC Network (17, 18, 266x179)
    Text {
        x: 28; y: 6
        text: "OSC Network"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 179; radius: 10
        color: root.cardBg

        Text {
            x: 13; y: 21; width: 69
            horizontalAlignment: Text.AlignRight
            text: "IP Address:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        // Apple's nib places octets 1&2 at abs y=35 (rel 17) and 3&4 at abs y=36 (rel 18)
        OctetField { x: 84;  y: 17; text: root.ip0; onEdited: function(v) { root.ip0 = v } }
        Text { x: 121; y: 22; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 129; y: 17; text: root.ip1; onEdited: function(v) { root.ip1 = v } }
        Text { x: 161; y: 22; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 169; y: 18; text: root.ip2; onEdited: function(v) { root.ip2 = v } }
        Text { x: 201; y: 22; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 209; y: 18; text: root.ip3; onEdited: function(v) { root.ip3 = v } }

        Rectangle { x: 12; y: 55.5; width: 238; height: 1; color: root.cardSep }

        Text {
            x: 59; y: 68; width: 81
            horizontalAlignment: Text.AlignRight
            text: "Port Number:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Rectangle {
            x: 141; y: 64; width: 45; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.portNumber
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelBold
                onTextEdited: root.portNumber = text
            }
        }

        Text {
            x: 39; y: 93; width: 99
            horizontalAlignment: Text.AlignRight
            text: "Max Frequency:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Rectangle {
            x: 141; y: 89; width: 38; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.maxFrequency
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelBold
                onTextEdited: root.maxFrequency = text
            }
        }
        Text {
            x: 185; y: 93
            text: "Hz"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }

        Rectangle { x: 12; y: 124.5; width: 238; height: 1; color: root.cardSep }

        Text {
            x: 15; y: 134; width: 236
            text: "A maximum frequency of \"0\" means running synchronously."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }

    // Card 2: OSC Arguments (17, 213, 266x161)
    Text {
        x: 28; y: 201
        text: "OSC Arguments"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 213; width: 266; height: 161; radius: 10
        color: root.cardBg

        // Table (abs 32, 224, 232x81 -> rel 15, 11)
        Item {
            x: 15; y: 11; width: 232; height: 81
            Rectangle { anchors.fill: parent; color: root.tblBorder }
            Item {
                x: 1; y: 1; width: 230; height: 79
                clip: true

                Rectangle {
                    x: 0; y: 0; width: 230; height: 27
                    color: root.tblHdrBg
                    Text {
                        x: 10; y: 7
                        text: "Key"
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: root.labelBold
                    }
                    Rectangle { x: 158; y: 6.5; width: 1; height: 15; color: root.tblHdrSep }
                    Text {
                        x: 164; y: 7
                        text: "Type"
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: root.labelBold
                    }
                    Rectangle { x: 227; y: 6.5; width: 1; height: 15; color: root.tblHdrSep }
                }
                Rectangle { x: 0; y: 27; width: 230; height: 1; color: root.tblHdrBottom }

                Column {
                    x: 0; y: 28; width: 230
                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            required property int index
                            width: 230
                            height: index < 3 ? 16 : 3
                            color: (index % 2 === 0) ? root.tblRowEven : root.tblRowOdd
                        }
                    }
                }
                Rectangle {
                    visible: root.dark
                    x: 0; y: 28; width: 230; height: 0.5
                    color: "#2e2e2e"
                }
            }
        }

        // - / + smallSquare pair (abs 32, 315, 35x16 -> rel 15, 102)
        Item {
            x: 15; y: 102; width: 35; height: 16
            Canvas {
                id: mpBg
                anchors.fill: parent
                Connections {
                    target: root
                    function onDarkChanged() { mpBg.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    const w = width, h = height
                    ctx.clearRect(0, 0, w, h)
                    if (root.dark) {
                        ctx.fillStyle = "#5c5c5c"
                        ctx.fillRect(0, 0, w, h)
                        const bands = [
                            [1.0, 4.0, "#454545"],
                            [5.0, 1.0, "#444444"],
                            [6.0, 2.0, "#434343"],
                            [8.0, 1.5, "#424242"],
                            [9.5, 0.5, "#414141"],
                            [10.0, 5.0, "#404040"]
                        ]
                        for (let i = 0; i < bands.length; i++) {
                            ctx.fillStyle = bands[i][2]
                            ctx.fillRect(1, bands[i][0], 16, bands[i][1])
                            ctx.fillRect(18, bands[i][0], 16, bands[i][1])
                        }
                        ctx.fillStyle = "#858585"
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
            // - on left
            Rectangle { x: 7; y: 7.25; width: 4; height: 1.5; color: root.signInk }
            // + on right
            Rectangle { x: 22.5; y: 7.25; width: 7; height: 1.5; color: root.signInk }
            Rectangle { x: 25.25; y: 4.5; width: 1.5; height: 7; color: root.signInk }

            MouseArea {
                x: 0; y: 0; width: 17; height: 16
                onClicked: {
                    if (root.oscArgs.length > 0) {
                        const next = root.oscArgs.slice()
                        next.pop()
                        root.oscArgs = next
                    }
                }
            }
            MouseArea {
                x: 18; y: 0; width: 17; height: 16
                onClicked: {
                    const next = root.oscArgs.slice()
                    next.push({ key: root.argKey || "/arg", type: root.argTypes[root.argTypeIndex] })
                    root.oscArgs = next
                }
            }
        }

        // Type popup (abs 72, 314, 195x20 -> rel 55, 101)
        Item {
            x: 55; y: 101; width: 195; height: 20
            Rectangle { anchors.fill: parent; radius: 5; color: root.cardPopupBg }
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: root.argTypes[root.argTypeIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            Canvas {
                id: argChev
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                Connections {
                    target: root
                    function onDarkChanged() { argChev.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevronInk
                    ctx.lineWidth = 1.2
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                    ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                    ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.argTypeIndex = (root.argTypeIndex + 1) % root.argTypes.length
            }
        }

        // Key TextField (abs 74, 338, 190x21 -> rel 57, 125)
        Rectangle {
            x: 57; y: 125; width: 190; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.argKey
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelBold
                onTextEdited: root.argKey = text
            }
        }
    }
}
