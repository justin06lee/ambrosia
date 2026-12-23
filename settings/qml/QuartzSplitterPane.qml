// QuartzSplitterPane.qml — Quartz Composer Input Splitter inspector pane (macOS 27.3)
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

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardSep: dark ? "#454343" : "#dedede"
    readonly property color cardPopupBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color tabOuterRim: dark ? "#454343" : "#ececec"
    readonly property color tabInnerRim: dark ? "#363434" : "#f4f4f4"
    readonly property color radioOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color radioOnBg: dark ? "#494747" : "#d4d4d4"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color tblBorder: dark ? "#414141" : "#e2e2e2"
    readonly property color tblHdrBg: dark ? "#272727" : "#f8f8f8"
    readonly property color tblHdrBottom: dark ? "#434343" : "#dfdfdf"
    readonly property color tblHdrSep: dark ? "#4b4b4b" : "#dfdfdf"
    readonly property color tblRowEven: dark ? "#272727" : "#f8f8f8"
    readonly property color tblRowOdd: dark ? "#343434" : "#edeeee"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"
    readonly property color dimNoteText: "#505050"
    readonly property color sepHintText: dark ? "#565656" : "#4e4e4e"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"
    readonly property color signInk: dark ? "#e0e0e0" : "#242424"

    component SmallPlusBg: Canvas {
        id: btnBg
        Connections {
            target: root
            function onDarkChanged() { btnBg.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            if (!ctx) return
            const w = width
            const h = height
            ctx.clearRect(0, 0, w, h)
            const rows = root.dark ? [
                "#605f5f","#605f5f","#4b4949","#4b4949","#4b4949","#4b4949","#4b4949","#4a4848",
                "#4a4848","#4a4848","#4a4848","#494747","#494747","#494747","#484646","#484646",
                "#484646","#484646","#474646","#474646","#474646","#464545","#464545","#464545",
                "#454444","#454444","#454444","#454444","#454444","#454343","#454343","#454343",
                "#454343","#454343","#605f5f","#605f5f"
            ] : [
                "#afafaf","#afafaf","#f3f3f3","#f3f3f3","#f3f3f3","#f3f3f3","#f3f3f3","#f2f2f2",
                "#f2f2f2","#f2f2f2","#f2f2f2","#f2f2f2","#f2f2f2","#f1f1f1","#f1f1f1","#f1f1f1",
                "#f1f1f1","#f1f1f1","#f0f0f0","#f0f0f0","#f0f0f0","#f0f0f0","#f0f0f0","#f0f0f0",
                "#efefef","#efefef","#efefef","#efefef","#efefef","#efefef","#eeeeee","#eeeeee",
                "#eeeeee","#eeeeee","#afafaf","#afafaf"
            ]
            for (let i = 0; i < rows.length; i++) {
                ctx.fillStyle = rows[i]
                ctx.fillRect(0, i * 0.5, w, 0.5)
            }
            ctx.fillStyle = root.dark ? "#605f5f" : "#afafaf"
            ctx.fillRect(0, 0, 1, h)
            ctx.fillRect(w - 1, 0, 1, h)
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
                    if (!ctx) return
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
                if (!ctx) return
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
                // Hairline at y=28 (0.5pt)
                Rectangle {
                    x: 0; y: 28; width: 246; height: 0.5
                    color: root.dark ? "#3a3a3a" : "#e2e2e2"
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
