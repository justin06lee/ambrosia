import QtQuick
import Ambrosia

// Contacts Mailing Label Printing Accessory Pane (ABLabelPrinting.nib, 349x319).
// Pixel-matched against macOS 27.3 Golden Gate Contacts.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 349
    implicitHeight: 319
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property int selectedTab: 0
    property bool showSelectedTabLabel: true
    property var pageTypes: ["Save", "Avery Standard", "Avery A4", "Dymo"]
    property int pageTypeIndex: 0
    property string pageModelText: ""
    property var sizeModes: ["prog", "Custom"]
    property int sizeModeIndex: 0
    property var units: ["Inches", "Centimeters"]
    property int unitIndex: 0

    property string marginTop: ""
    property string marginBottom: ""
    property string marginLeft: ""
    property string marginRight: ""
    property string labelRows: ""
    property string labelColumns: ""
    property string gutterHorizontal: ""
    property string gutterVertical: ""

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color boxBorder: dk ? "#454343" : "#ececec"
    readonly property color boxBorderInner: dk ? "#363434" : "#f4f4f4"
    readonly property color boxFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color segTrack: dk ? "#353333" : "#ebebeb"
    readonly property color segActive: dk ? "#242222" : "#ffffff"
    readonly property color popFill: dk ? "#3b3939" : "#e4e4e4"
    readonly property color popPressed: dk ? "#4c4b4b" : "#d6d6d6"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#3f3d3d" : "#d2d2d2"
    readonly property color comboPillFill: dk ? "#2c2c2c" : "#e9e9e9"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#787777" : "#808080"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Tab box (x=0..349, y=10..319, 2-px nested rim)
    Rectangle {
        x: 0
        y: 10
        width: 349
        height: 309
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

    // Segmented control: Layout | Label (x=109, y=-1.5, w=131, h=24)
    Rectangle {
        x: 109
        y: -1.5
        width: 131
        height: 24
        radius: 6
        color: root.segTrack

        Rectangle {
            x: root.selectedTab === 0 ? 2 : 65.5
            y: 2
            width: 63.5
            height: 20
            radius: 5
            color: root.segActive
        }

        Repeater {
            model: [
                { label: "Layout", x: 0,    w: 65.5 },
                { label: "Label",  x: 65.5, w: 65.5 }
            ]

            Item {
                x: modelData.x
                y: 0
                width: modelData.w
                height: 24

                Text {
                    visible: index !== root.selectedTab || root.showSelectedTabLabel
                    anchors.centerIn: parent
                    text: modelData.label
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.textControl
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedTab = index
                }
            }
        }
    }

    // Page: row
    Text {
        x: 12
        y: 48
        width: 36.5
        height: 16
        text: "Page:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 56.5
        y: 44
        width: 148
        height: 24
        radius: 6
        color: pageMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.pageTypes[root.pageTypeIndex] || ""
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
            id: pageMa
            anchors.fill: parent
            onClicked: root.pageTypeIndex = (root.pageTypeIndex + 1) % root.pageTypes.length
        }
    }

    // ComboBox (x=211.5, y=43, w=115.5, h=26 with 1pt border)
    Rectangle {
        x: 211.5
        y: 43
        width: 115.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 0
            width: parent.width - 32
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            text: root.pageModelText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.pageModelText = text
        }

        Rectangle {
            x: 87.5
            y: 4
            width: 23
            height: 18
            radius: 4.5
            color: root.comboPillFill

            Canvas {
                anchors.fill: parent
                property bool dark: root.dk
                onDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e2e2e2" : "#1f1f1f"
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.0, 7.2)
                    ctx.lineTo(11.5, 10.7)
                    ctx.lineTo(15.0, 7.2)
                    ctx.stroke()
                }
            }
        }
    }

    // Size: row
    Text {
        x: 17
        y: 82
        width: 31.5
        height: 16
        text: "Size:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 56.5
        y: 78
        width: 148
        height: 24
        radius: 6
        color: szMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.sizeModes[root.sizeModeIndex] || ""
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
            id: szMa
            anchors.fill: parent
            onClicked: root.sizeModeIndex = (root.sizeModeIndex + 1) % root.sizeModes.length
        }
    }

    Rectangle {
        x: 212.5
        y: 78
        width: 113.5
        height: 24
        radius: 6
        color: unitMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.units[root.unitIndex] || ""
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
            id: unitMa
            anchors.fill: parent
            onClicked: root.unitIndex = (root.unitIndex + 1) % root.units.length
        }
    }

    // Section headers: Margins:, Labels:, Gutters:
    Repeater {
        model: [
            { text: "Margins:", y: 111 },
            { text: "Labels:",  y: 199 },
            { text: "Gutters:", y: 252 }
        ]

        Text {
            x: 11
            y: modelData.y
            height: 16
            text: modelData.text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textSecondary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }

    // 8 numeric fields (4 pairs of 9pt Bold label + 60x24 field)
    Repeater {
        model: [
            { label: "Top:",        lx: 52.5,  lw: 22.5, ly: 137, fx: 83,  fy: 130.5, key: "marginTop" },
            { label: "Bottom:",     lx: 218.0, lw: 40.0, ly: 137, fx: 266, fy: 130.5, key: "marginBottom" },
            { label: "Left:",       lx: 51.0,  lw: 24.0, ly: 171, fx: 83,  fy: 164.5, key: "marginLeft" },
            { label: "Right:",      lx: 227.5, lw: 30.5, ly: 171, fx: 266, fy: 164.5, key: "marginRight" },
            { label: "Rows:",       lx: 44.5,  lw: 30.5, ly: 225, fx: 83,  fy: 218.5, key: "labelRows" },
            { label: "Columns:",    lx: 211.5, lw: 46.5, ly: 225, fx: 266, fy: 218.5, key: "labelColumns" },
            { label: "Horizontal:", lx: 21.0,  lw: 54.0, ly: 278, fx: 83,  fy: 271.5, key: "gutterHorizontal" },
            { label: "Vertical:",   lx: 216.0, lw: 42.0, ly: 278, fx: 266, fy: 271.5, key: "gutterVertical" }
        ]

        Item {
            Text {
                x: modelData.lx
                y: modelData.ly
                width: modelData.lw
                height: 11
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 9
                font.weight: Font.Bold
                font.variableAxes: ({ opsz: 9 })
                color: root.textPrimary
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: modelData.fx - 1
                y: modelData.fy - 1
                width: 62
                height: 26
                radius: 6
                color: root.fieldFill
                border.width: 1
                border.color: root.fieldBorder

                TextInput {
                    anchors.fill: parent
                    anchors.leftMargin: 5
                    anchors.rightMargin: 5
                    verticalAlignment: TextInput.AlignVCenter
                    text: root[modelData.key]
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.textPrimary
                    clip: true
                    renderType: Text.NativeRendering
                    onTextEdited: root[modelData.key] = text
                }
            }
        }
    }
}
