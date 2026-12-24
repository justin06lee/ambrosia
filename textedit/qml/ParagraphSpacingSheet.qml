import QtQuick
import Ambrosia

// AppKit Line & Paragraph Spacing Sheet (AppKit.framework/NSTextRulerOptions.nib, 293x267).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 293
    implicitHeight: 267
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property int heightComparator: 0 // 0 = '=', 1 = '>='
    property string multipleText: "0.0"
    property string minHeightText: "0.0"
    property string maxHeightText: "0.0"
    property string interLineText: "0.0"
    property string beforeText: "0.0"
    property string afterText: "0.0"

    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color segSelected: dk ? "#4f4d4d" : "#cdcdcd"
    readonly property color stepBotFill: dk ? "#2c2a2a" : "#f5f5f5"
    readonly property color stepMidRule: dk ? "#4c4a4a" : "#d3d3d3"
    readonly property color stepGlyph: dk ? "#a2a1a1" : "#787878"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component ValueRow: Item {
        property string valueText: "0.0"
        property string unitText: "points"
        property bool bottomDisabled: true
        x: 171
        width: 106
        height: 24

        Rectangle {
            x: 0
            y: 0
            width: 38.5
            height: 24
            radius: 6
            color: root.fieldRim

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 5
                color: root.fieldFill

                TextInput {
                    anchors.fill: parent
                    anchors.leftMargin: 4
                    anchors.rightMargin: 5
                    text: parent.parent.parent.valueText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ "opsz": 11 })
                    font.features: ({ "tnum": 1 })
                    color: root.textPrimary
                    horizontalAlignment: TextInput.AlignRight
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    renderType: Text.NativeRendering
                }
            }
        }

        // Stepper (212.5, rowY-1, 20x23)
        Rectangle {
            x: 41.5
            y: 0.5
            width: 20
            height: 23
            radius: 5
            color: parent.bottomDisabled ? root.stepBotFill : root.ctrlFill
            clip: true

            Rectangle {
                visible: parent.parent.bottomDisabled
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
                    ctx.beginPath()
                    ctx.moveTo(6.2, 7.2); ctx.lineTo(10.0, 3.6); ctx.lineTo(13.8, 7.2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(6.2, 15.8); ctx.lineTo(10.0, 19.4); ctx.lineTo(13.8, 15.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 69.5
            y: 5
            height: 14
            text: parent.unitText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }

    // Labels
    Text { x: 20; y: 25; height: 14; text: "Line height multiple"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 20; y: 78; height: 14; text: "Line height"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 20; y: 129; height: 14; text: "Inter-line spacing"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 20; y: 180; height: 14; text: "Paragraph spacing"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 124; y: 163; width: 42; height: 14; text: "before"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 124; y: 197; width: 42; height: 14; text: "after"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }

    // Line height comparator segmented control (= | ≥) (120, 58, 44x20)
    Rectangle {
        x: 120
        y: 58
        width: 44
        height: 20
        radius: 5
        color: root.ctrlFill

        Rectangle {
            x: root.heightComparator === 0 ? 0 : 22
            y: 0
            width: 22
            height: 20
            radius: 5
            color: root.segSelected
        }

        Text {
            x: 0; y: 0; width: 22; height: 20
            text: "="
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ "opsz": 12 })
            color: root.textControl
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.heightComparator = 0 }
        }

        Text {
            x: 22; y: 0; width: 22; height: 20
            text: "≥"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ "opsz": 12 })
            color: root.textControl
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.heightComparator = 1 }
        }
    }

    // Max line height button (≤) (134, 92, 30x20)
    Rectangle {
        x: 134
        y: 92
        width: 30
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "≤"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ "opsz": 12 })
            color: root.textControl
            renderType: Text.NativeRendering
        }
    }

    // 6 numeric field + stepper + unit rows
    ValueRow { y: 20; valueText: root.multipleText; unitText: "times"; bottomDisabled: false }
    ValueRow { y: 56; valueText: root.minHeightText; unitText: "points"; bottomDisabled: true }
    ValueRow { y: 90; valueText: root.maxHeightText; unitText: "points"; bottomDisabled: true }
    ValueRow { y: 124; valueText: root.interLineText; unitText: "points"; bottomDisabled: false }
    ValueRow { y: 158; valueText: root.beforeText; unitText: "points"; bottomDisabled: true }
    ValueRow { y: 192; valueText: root.afterText; unitText: "points"; bottomDisabled: true }

    // Cancel (149, 231, 58x20)
    Rectangle {
        x: 149
        y: 231
        width: 58
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // OK (215, 231, 58x20)
    Rectangle {
        x: 215
        y: 231
        width: 58
        height: 20
        radius: 5
        color: okMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
