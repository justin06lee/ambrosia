import QtQuick
import Ambrosia

// AppKit Text Table Options Inspector Panel (AppKit.framework/NSTableOptionsPanel.nib, 230x322).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 230
    implicitHeight: 322
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string rowsText: "3"
    property string columnsText: "3"
    property string borderWidthText: "1"
    property string backgroundMode: "None"
    property color borderColor: "#1537ff"
    property color backgroundColor: "#1537ff"

    signal mergeCellsClicked()
    signal splitCellsClicked()
    signal nestTableClicked()
    signal backgroundPopupClicked()
    signal borderColorClicked()
    signal backgroundColorClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color stepBotFill: dk ? "#2c2a2a" : "#f5f5f5"
    readonly property color stepMidRule: dk ? "#4c4a4a" : "#d3d3d3"
    readonly property color stepGlyph: dk ? "#a2a1a1" : "#787878"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color segDivider: dk ? "#696767" : "#b4b4b4"
    readonly property color wellOuter: dk ? "#393838" : "#e6e6e6"
    readonly property color wellInnerRim: dk ? "#3557ff" : "#0017df"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SectionTitle: Text {
        x: 20
        height: 14
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    component NumericField: Rectangle {
        property alias valueText: ti.text
        x: 19
        width: 57
        height: 24
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                id: ti
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 6
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                horizontalAlignment: TextInput.AlignRight
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    component TwoToneStepper: Item {
        property bool bottomDisabled: true
        x: 83
        width: 20
        height: 23

        Rectangle {
            anchors.fill: parent
            radius: 5
            color: parent.bottomDisabled ? root.stepBotFill : root.ctrlFill
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: parent.width
                height: 11.5
                radius: 5
                color: root.ctrlFill

                Rectangle {
                    x: 0
                    y: 6
                    width: parent.width
                    height: 5.5
                    color: root.ctrlFill
                }
            }

            Rectangle {
                x: 0
                y: 11
                width: parent.width
                height: 1
                color: root.stepMidRule
            }

            Canvas {
                property color ink: root.stepGlyph
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    // Up chevron
                    ctx.beginPath()
                    ctx.moveTo(6.2, 7.2)
                    ctx.lineTo(10.0, 3.6)
                    ctx.lineTo(13.8, 7.2)
                    ctx.stroke()
                    // Down chevron
                    ctx.beginPath()
                    ctx.moveTo(6.2, 15.8)
                    ctx.lineTo(10.0, 19.4)
                    ctx.lineTo(13.8, 15.8)
                    ctx.stroke()
                }
            }
        }
    }

    component SmallActionButton: Rectangle {
        property string label: ""
        signal triggered()
        x: 124.5
        width: 85.5
        height: 20
        radius: 5
        color: ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    component PillColorWell: Rectangle {
        property color swatchColor: "#1537ff"
        signal triggered()
        x: 130
        width: 80
        height: 26
        radius: 13
        color: root.wellOuter

        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: 10
            color: root.wellInnerRim

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 9
                color: swatchColor
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    component SegmentedStrip: Rectangle {
        y: 147
        width: 68
        height: 24
        radius: 6
        color: root.ctrlFill

        Repeater {
            model: [17, 34, 51]
            Rectangle {
                x: modelData
                y: 5
                width: 1
                height: 14
                color: root.segDivider
            }
        }
    }

    // Section 1: Rows / Columns + Merge/Split/Nest
    SectionTitle { y: 20; text: "Rows" }
    NumericField { y: 35; valueText: root.rowsText }
    TwoToneStepper { y: 35.5 }

    SectionTitle { y: 66; text: "Columns" }
    NumericField { y: 81; valueText: root.columnsText }
    TwoToneStepper { y: 81.5 }

    SmallActionButton { y: 34; label: "Merge Cells"; onTriggered: root.mergeCellsClicked() }
    SmallActionButton { y: 60; label: "Split Cells"; onTriggered: root.splitCellsClicked() }
    SmallActionButton { y: 88; label: "Nest Table"; onTriggered: root.nestTableClicked() }

    Rectangle { x: 20; y: 115.5; width: 190; height: 1; color: root.ruleColor }

    // Section 2: Alignment
    SectionTitle { y: 125; text: "Alignment" }
    SegmentedStrip { x: 20 }
    SegmentedStrip { x: 142 }

    Rectangle { x: 20; y: 180.5; width: 190; height: 1; color: root.ruleColor }

    // Section 3: Cell Border
    SectionTitle { y: 190; text: "Cell Border" }
    NumericField { y: 211; valueText: root.borderWidthText }
    TwoToneStepper { y: 211.5; bottomDisabled: false }

    Text {
        x: 107
        y: 216
        width: 18
        height: 14
        text: "px"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    PillColorWell {
        y: 210
        swatchColor: root.borderColor
        onTriggered: root.borderColorClicked()
    }

    Rectangle { x: 20; y: 243.5; width: 190; height: 1; color: root.ruleColor }

    // Section 4: Cell Background
    SectionTitle { y: 253; text: "Cell Background" }

    Rectangle {
        x: 20
        y: 275
        width: 102
        height: 20
        radius: 5
        color: bgPopMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.backgroundMode
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.8)
                ctx.lineTo(4.5, 1.5)
                ctx.lineTo(7.0, 3.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 6.2)
                ctx.lineTo(4.5, 8.5)
                ctx.lineTo(7.0, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            id: bgPopMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.backgroundPopupClicked()
        }
    }

    PillColorWell {
        y: 272
        swatchColor: root.backgroundColor
        onTriggered: root.backgroundColorClicked()
    }
}
