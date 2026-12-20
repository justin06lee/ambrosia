// QuartzMidiControllersPane.qml — Quartz Composer MIDI Controllers Receiver inspector pane
// Nib: QuartzComposer.framework/QCMidiControllersUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool allSources: false
    property int sourceIndex: 0
    property var channels: [
        false, false, false, false, false, false, false, false,
        false, false, false, false, false, false, false, false
    ]
    property int controllerIndex: 0
    property bool learning: false

    readonly property var sourceItems: ["Select Sources..."]
    readonly property var controllerItems: ["Select Controllers..."]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color cardSep: dark ? "#4e4d4d" : "#e4e4e4"
    readonly property color cardPopupBg: dark ? "#424141" : "#e9e9e9"
    readonly property color cardCbOffBg: dark ? "#484747" : "#e5e5e5"
    readonly property color cardCbOnBg: dark ? "#525151" : "#dddddd"
    readonly property color checkInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color titleText: dark ? "#e5e5e5" : "#262626"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnTextOn: dark ? "#ffffff" : "#262626"
    readonly property color chevronInk: dark ? "#e5e5e5" : "#262626"

    component PullDownPopup: Item {
        id: pop
        property string currentText: ""
        property var items: []
        property int selectedIndex: 0
        signal picked(int idx)
        height: 20

        Rectangle {
            anchors.fill: parent
            radius: 5
            color: root.cardPopupBg
        }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: pop.currentText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: chevCanvas
            width: 10; height: 10
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.6)
                ctx.lineTo(5.0, 6.6)
                ctx.lineTo(8.0, 3.6)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: if (pop.items.length > 0) pop.picked((pop.selectedIndex + 1) % pop.items.length)
        }
    }

    component SmallSquareBg: Canvas {
        id: sqBg
        property bool active: false
        property bool wideLearn: false
        onActiveChanged: requestPaint()
        Connections {
            target: root
            function onDarkChanged() { sqBg.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            const w = width
            const h = height
            ctx.clearRect(0, 0, w, h)
            if (root.dark) {
                if (sqBg.active) {
                    ctx.fillStyle = "#979797"
                    ctx.fillRect(0, 0, w, h)
                    return
                }
                ctx.fillStyle = "#6d6c6c"
                ctx.fillRect(0, 0, w, h)
                const bands = sqBg.wideLearn ? [
                    [1.0, 2.0, "#555454"],
                    [3.0, 3.0, "#545454"],
                    [6.0, 1.5, "#525252"],
                    [7.5, 2.5, "#525151"],
                    [10.0, 2.0, "#515050"],
                    [12.0, 1.5, "#504f4f"],
                    [13.5, 2.5, "#4f4e4e"],
                    [16.0, 3.0, "#4e4d4d"]
                ] : [
                    [1.0, 2.0, "#555454"],
                    [3.0, 3.0, "#545454"],
                    [6.0, 1.5, "#525252"],
                    [7.5, 2.0, "#525151"],
                    [9.5, 2.0, "#515050"],
                    [11.5, 2.0, "#504f4f"],
                    [13.5, 2.5, "#4f4e4e"],
                    [16.0, 3.0, "#4e4d4d"]
                ]
                for (let i = 0; i < bands.length; i++) {
                    ctx.fillStyle = bands[i][2]
                    ctx.fillRect(1, bands[i][0], w - 2, bands[i][1])
                }
            } else {
                ctx.fillStyle = "#b4b4b4"
                ctx.fillRect(0, 0, w, h)
                const bands = sqBg.active ? [
                    [1.0, 2.5, "#d6d6d6"],
                    [3.5, 1.5, "#d5d5d5"],
                    [5.0, 1.0, "#d4d4d4"],
                    [6.0, 1.5, "#d3d3d3"],
                    [7.5, 0.5, "#d2d2d2"],
                    [8.0, 1.0, "#d1d1d1"],
                    [9.0, 2.0, "#d0d0d0"],
                    [11.0, 0.5, "#cfcfcf"],
                    [11.5, 1.0, "#cecece"],
                    [12.5, 0.5, "#cdcdcd"],
                    [13.0, 2.5, "#cbcbcb"],
                    [15.5, 1.5, "#cacaca"],
                    [17.0, 2.0, "#c9c9c9"]
                ] : (sqBg.wideLearn ? [
                    [1.0, 6.0, "#f9f9f9"],
                    [7.0, 3.0, "#f8f8f8"],
                    [10.0, 3.0, "#f7f7f7"],
                    [13.0, 3.5, "#f6f6f6"],
                    [16.5, 2.5, "#f5f5f5"]
                ] : [
                    [1.0, 6.5, "#f9f9f9"],
                    [7.5, 2.5, "#f8f8f8"],
                    [10.0, 3.0, "#f7f7f7"],
                    [13.0, 4.0, "#f6f6f6"],
                    [17.0, 2.0, "#f5f5f5"]
                ])
                for (let i = 0; i < bands.length; i++) {
                    ctx.fillStyle = bands[i][2]
                    ctx.fillRect(1, bands[i][0], w - 2, bands[i][1])
                }
            }
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Card 1: Midi Sources (17, 18, 266x62)
    Text {
        x: 28; y: 6
        text: "Midi Sources"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.titleText
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 62; radius: 10
        color: root.cardBg

        Item {
            x: 13; y: 21; width: 36; height: 16
            Rectangle {
                x: 0; y: 1; width: 14; height: 14; radius: 4
                color: root.allSources ? root.cardCbOnBg : root.cardCbOffBg
                Canvas {
                    id: allChk
                    anchors.fill: parent
                    visible: root.allSources
                    onVisibleChanged: requestPaint()
                    Connections {
                        target: root
                        function onDarkChanged() { allChk.requestPaint() }
                    }
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = root.checkInk
                        ctx.lineWidth = 1.65
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.4, 7.2)
                        ctx.lineTo(5.9, 9.9)
                        ctx.lineTo(10.6, 4.1)
                        ctx.stroke()
                    }
                }
            }
            Text {
                x: 18; y: 1
                text: "All"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.allSources = !root.allSources
            }
        }

        PullDownPopup {
            x: 60; y: 20; width: 189
            items: root.sourceItems
            selectedIndex: root.sourceIndex
            currentText: root.sourceItems[root.sourceIndex]
            onPicked: function(idx) { root.sourceIndex = idx }
        }
    }

    // Card 2: Midi Channels (17, 96, 266x85)
    Text {
        x: 28; y: 84
        text: "Midi Channels"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.titleText
    }
    Rectangle {
        x: 17; y: 96; width: 266; height: 85; radius: 10
        color: root.cardBg

        Repeater {
            model: 16
            delegate: Item {
                id: chCell
                required property int index
                readonly property int col: index % 8
                readonly property int row: Math.floor(index / 8)
                readonly property bool isOn: root.channels[index] === true
                x: 28 + col * 26
                y: 20 + row * 22
                width: 24; height: 20

                SmallSquareBg {
                    anchors.fill: parent
                    active: chCell.isOn
                }
                Text {
                    anchors.centerIn: parent
                    text: String(chCell.index + 1)
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: chCell.isOn ? root.btnTextOn : root.btnText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        const next = root.channels.slice()
                        next[chCell.index] = !next[chCell.index]
                        root.channels = next
                    }
                }
            }
        }
    }

    // Card 3: Observed Midi Controllers (17, 197, 266x131)
    Text {
        x: 28; y: 185
        text: "Observed Midi Controllers"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.titleText
    }
    Rectangle {
        x: 17; y: 197; width: 266; height: 131; radius: 10
        color: root.cardBg

        PullDownPopup {
            x: 17; y: 11; width: 228
            items: root.controllerItems
            selectedIndex: root.controllerIndex
            currentText: root.controllerItems[root.controllerIndex]
            onPicked: function(idx) { root.controllerIndex = idx }
        }

        Rectangle {
            x: 12; y: 35.5; width: 238; height: 1
            color: root.cardSep
        }

        Item {
            x: 20; y: 45; width: 222; height: 20
            SmallSquareBg {
                anchors.fill: parent
                active: root.learning
                wideLearn: true
            }
            Text {
                anchors.centerIn: parent
                text: "Learn Controller To Observe"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.learning ? root.btnTextOn : root.btnText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.learning = !root.learning
            }
        }

        Text {
            x: 17; y: 73; width: 228
            text: "Automatically add the next modified Midi controller to the list of observed controllers by activating this button."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.titleText
        }
    }
}
