// QuartzSplitterPane.qml — Quartz Composer Input Splitter inspector pane
// Nib: QuartzComposer.framework/QCSplitterUI-view-300x422 (300x422)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 422
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int typeIndex: 0
    property int indexMode: 0 // 0=Labeled Indices, 1=Limited, 2=Unlimited
    property var labelRows: []

    readonly property var typeItems: [
        "Virtual", "Boolean", "Index", "Number", "Color", "String",
        "Image", "Structure", "Mesh", "Interaction"
    ]

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#252525" : "#eeeeee"
    readonly property color cardSep: dark ? "#404040" : "#d6d6d6"
    readonly property color cardPopupBg: dark ? "#363636" : "#dcdcdc"
    readonly property color tabOuterRim: dark ? "#404040" : "#e4e4e4"
    readonly property color tabInnerRim: dark ? "#313131" : "#ebebeb"
    readonly property color radioOffBg: dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color radioOnBg: dark ? "#444444" : "#cdcdcd"
    readonly property color radioDot: dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color tblBorder: dark ? "#3b3b3b" : "#dedede"
    readonly property color tblHdrBg: dark ? "#252525" : "#f7f7f7"
    readonly property color tblHdrBottom: dark ? "#3e3e3e" : "#dedede"
    readonly property color tblHdrSep: dark ? "#484848" : "#dedede"
    readonly property color tblRowEven: dark ? "#252525" : "#f7f7f7"
    readonly property color tblRowOdd: dark ? "#303030" : "#eceded"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"
    readonly property color labelText: dark ? "#dddddd" : "#262626"
    readonly property color dimNoteText: "#515151"
    readonly property color sepHintText: dark ? "#565656" : "#4e4e4e"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#262626"
    readonly property color signInk: dark ? "#fafafa" : "#0b0b0b"

    component SmallPlusBg: Canvas {
        id: btnBg
        Connections {
            target: root
            function onDarkChanged() { btnBg.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            const w = width
            const h = height
            ctx.clearRect(0, 0, w, h)
            if (root.dark) {
                ctx.fillStyle = "#5b5b5b"
                ctx.fillRect(0, 0, w, h)
                const bands = [
                    [1.0, 2.5, "#464646"],
                    [3.5, 2.0, "#454545"],
                    [5.5, 1.5, "#444444"],
                    [7.0, 2.0, "#434343"],
                    [9.0, 1.5, "#424242"],
                    [10.5, 1.5, "#414141"],
                    [12.0, 2.5, "#404040"],
                    [14.5, 2.5, "#3f3f3f"]
                ]
                for (let i = 0; i < bands.length; i++) {
                    ctx.fillStyle = bands[i][2]
                    ctx.fillRect(1, bands[i][0], w - 2, bands[i][1])
                }
            } else {
                ctx.fillStyle = "#aeaeae"
                ctx.fillRect(0, 0, w, h)
                const bands = [
                    [1.0, 2.5, "#f2f2f2"],
                    [3.5, 3.5, "#f1f1f1"],
                    [7.0, 2.5, "#f0f0f0"],
                    [9.5, 2.0, "#efefef"],
                    [11.5, 3.5, "#eeeeee"],
                    [15.0, 2.0, "#ededed"]
                ]
                for (let i = 0; i < bands.length; i++) {
                    ctx.fillStyle = bands[i][2]
                    ctx.fillRect(1, bands[i][0], w - 2, bands[i][1])
                }
            }
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Top Card: Type selector (17, 18, 266x134)
    Rectangle {
        x: 17; y: 18; width: 266; height: 134; radius: 10
        color: root.cardBg

        Text {
            x: 22; y: 17; width: 67
            horizontalAlignment: Text.AlignRight
            text: "Type:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Item {
            x: 91; y: 15; width: 126; height: 20
            Rectangle {
                anchors.fill: parent; radius: 5
                color: root.cardPopupBg
            }
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: root.typeItems[root.typeIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            Canvas {
                id: typeChev
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                Connections {
                    target: root
                    function onDarkChanged() { typeChev.requestPaint() }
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
                onClicked: root.typeIndex = (root.typeIndex + 1) % root.typeItems.length
            }
        }
        Rectangle { x: 12; y: 49.5; width: 238; height: 1; color: root.cardSep }
        Text {
            x: 17; y: 59; width: 228
            text: "If set to \"Virtual\", the splitter will transmit any kind of values.\nOtherwise, only values of the specified type will be accepted."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }

    // Bottom NSTabView tabless box (19, 156, 262x246, r=4, double 0.5pt rim)
    Item {
        x: 19; y: 156; width: 262; height: 246

        Canvas {
            id: tabBoxCanvas
            anchors.fill: parent
            Connections {
                target: root
                function onDarkChanged() { tabBoxCanvas.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                function rr(x, y, w, h, r) {
                    ctx.beginPath()
                    ctx.moveTo(x + r, y)
                    ctx.lineTo(x + w - r, y)
                    ctx.arcTo(x + w, y, x + w, y + r, r)
                    ctx.lineTo(x + w, y + h - r)
                    ctx.arcTo(x + w, y + h, x + w - r, y + h, r)
                    ctx.lineTo(x + r, y + h)
                    ctx.arcTo(x, y + h, x, y + h - r, r)
                    ctx.lineTo(x, y + r)
                    ctx.arcTo(x, y, x + r, y, r)
                    ctx.closePath()
                }
                rr(0, 0, width, height, 4)
                ctx.fillStyle = root.tabOuterRim
                ctx.fill()
                rr(0.5, 0.5, width - 1, height - 1, 3.5)
                ctx.fillStyle = root.tabInnerRim
                ctx.fill()
                rr(1.0, 1.0, width - 2, height - 2, 3.0)
                ctx.fillStyle = root.cardBg
                ctx.fill()
            }
        }

        // 3 Radio buttons (abs x=26, y=167/187/207 -> rel x=7, y=11/31/51)
        Repeater {
            model: ["Labeled Indices", "Limited", "Unlimited"]
            delegate: Item {
                id: radRow
                required property int index
                required property string modelData
                readonly property bool selected: root.indexMode === index
                x: 7; y: 11 + index * 20; width: 190; height: 14

                Rectangle {
                    x: 0; y: 0; width: 14; height: 14; radius: 7
                    color: radRow.selected ? root.radioOnBg : root.radioOffBg
                    Rectangle {
                        visible: radRow.selected
                        anchors.centerIn: parent
                        width: 4; height: 4; radius: 2
                        color: root.radioDot
                    }
                }
                Text {
                    x: 18; y: 0
                    text: radRow.modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.indexMode = radRow.index
                }
            }
        }

        // Table (abs x=26, y=233, 248x130 -> rel x=7, y=77)
        Item {
            x: 7; y: 77; width: 248; height: 130

            Rectangle {
                anchors.fill: parent
                color: root.tblBorder
            }
            Item {
                x: 1; y: 1; width: 246; height: 128
                clip: true

                // Header (27pt tall + 1pt bottom divider)
                Rectangle {
                    x: 0; y: 0; width: 246; height: 27
                    color: root.tblHdrBg
                    Text {
                        x: 10; y: 7
                        text: "Index"
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: root.labelBold
                    }
                    Rectangle {
                        x: 50; y: 6.5; width: 1; height: 15
                        color: root.tblHdrSep
                    }
                    Text {
                        x: 56; y: 7
                        text: "Label"
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: root.labelBold
                    }
                    Rectangle {
                        x: 243; y: 6.5; width: 1; height: 15
                        color: root.tblHdrSep
                    }
                }
                Rectangle {
                    x: 0; y: 27; width: 246; height: 1
                    color: root.tblHdrBottom
                }

                // Alternating 16pt rows (y=28..128)
                Column {
                    x: 0; y: 28; width: 246
                    Repeater {
                        model: 7
                        delegate: Rectangle {
                            required property int index
                            width: 246
                            height: index < 6 ? 16 : 4
                            color: (index % 2 === 0) ? root.tblRowEven : root.tblRowOdd
                        }
                    }
                }
                // Dark hairline at y=28 (0.5pt #353535)
                Rectangle {
                    visible: root.dark
                    x: 0; y: 28; width: 246; height: 0.5
                    color: "#353535"
                }
            }
        }

        // + and - smallSquare buttons (abs x=26/46, y=374, 20x18 -> rel x=7/27, y=218)
        Item {
            x: 7; y: 218; width: 20; height: 18
            SmallPlusBg { anchors.fill: parent }
            Rectangle {
                anchors.centerIn: parent
                width: 7; height: 1.5
                color: root.signInk
            }
            Rectangle {
                anchors.centerIn: parent
                width: 1.5; height: 7
                color: root.signInk
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    const next = root.labelRows.slice()
                    next.push({ idx: next.length, label: "" })
                    root.labelRows = next
                }
            }
        }
        Item {
            x: 27; y: 218; width: 20; height: 18
            SmallPlusBg { anchors.fill: parent }
            Rectangle {
                anchors.centerIn: parent
                width: 5; height: 1.5
                color: root.dark ? "#b0b0b0" : "#727272"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (root.labelRows.length > 0) {
                        const next = root.labelRows.slice()
                        next.pop()
                        root.labelRows = next
                    }
                }
            }
        }

        Text {
            x: 54; y: 220; width: 194
            horizontalAlignment: Text.AlignRight
            text: "Use \"-\" as a label for a separator"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.sepHintText
        }
    }
}
