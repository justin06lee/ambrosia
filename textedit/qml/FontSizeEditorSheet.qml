import QtQuick
import Ambrosia

// AppKit Font Sizes Editor Sheet (AppKit.framework/NSFontPanel.nib, 366x205).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 366
    implicitHeight: 205
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool fixedListChecked: false
    property bool adjustableSliderChecked: false
    property string newSizeText: ""
    property string maxSizeText: "72"
    property string minSizeText: "9"

    signal addSizeClicked()
    signal removeSizeClicked()
    signal resetSizesClicked()
    signal doneClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#434141" : "#dbdbdb"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color squareRim: dk ? "#2f2d2d" : "#f2f2f2"
    readonly property color accentGlyph: dk ? "#0d87ff" : "#0070f5"
    readonly property color trackUnfilled: dk ? "#393838" : "#e6e6e6"
    readonly property color trackFilled: dk ? "#545454" : "#c4c4c4"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 148.5
        height: 16
        text: "Display Font Sizes as:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    component CheckRow: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 40
        width: 130
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: parent.checked ? root.cbOn : root.cbOff

            Canvas {
                visible: parent.parent.checked
                property color ink: root.textControl
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#e3e3e3" : "#343434"
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    CheckRow {
        y: 44
        label: "Fixed List"
        checked: root.fixedListChecked
        onToggled: root.fixedListChecked = !root.fixedListChecked
    }

    CheckRow {
        y: 66
        label: "Adjustable Slider"
        checked: root.adjustableSliderChecked
        onToggled: root.adjustableSliderChecked = !root.adjustableSliderChecked
    }

    // Sizes table well (212, 20, 46x82)
    Rectangle {
        x: 212
        y: 20
        width: 46
        height: 82
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellFill
        }
    }

    // New Size row
    Text {
        x: 157
        y: 113
        width: 52
        height: 13
        text: "New Size:"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ "opsz": 10 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 211
        y: 104
        width: 48
        height: 27
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                text: root.newSizeText
                onTextEdited: root.newSizeText = text
                font.family: Theme.uiFont
                font.pixelSize: 14
                font.variableAxes: ({ "opsz": 14 })
                color: root.textPrimary
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Plus / Minus square buttons (212, 132, 22x20) & (236, 132, 22x20)
    Rectangle {
        x: 212
        y: 132
        width: 22
        height: 20
        radius: 5
        color: root.bgColor
        border.width: 1
        border.color: root.squareRim

        Canvas {
            property color ink: root.accentGlyph
            onInkChanged: requestPaint()
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(6.0, 10.0)
                ctx.lineTo(16.0, 10.0)
                ctx.moveTo(11.0, 5.0)
                ctx.lineTo(11.0, 15.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addSizeClicked()
        }
    }

    Rectangle {
        x: 236
        y: 132
        width: 22
        height: 20
        radius: 5
        color: root.bgColor
        border.width: 1
        border.color: root.squareRim

        Canvas {
            property color ink: root.accentGlyph
            onInkChanged: requestPaint()
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(6.0, 10.0)
                ctx.lineTo(16.0, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeSizeClicked()
        }
    }

    // Right column: Max, vertical slider, Min
    Text {
        x: 271
        y: 22
        width: 27
        height: 13
        text: "Max:"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ "opsz": 10 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 300
        y: 13
        width: 47
        height: 27
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                text: root.maxSizeText
                onTextEdited: root.maxSizeText = text
                font.family: Theme.uiFont
                font.pixelSize: 14
                font.variableAxes: ({ "opsz": 14 })
                color: root.textPrimary
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Vertical slider track (320.5, 45, 6x81)
    Rectangle {
        x: 320.5
        y: 45
        width: 6
        height: 81
        radius: 3
        color: root.trackUnfilled
        clip: true

        Rectangle {
            x: 0
            y: 67
            width: parent.width
            height: 14
            radius: 3
            color: root.trackFilled
        }
    }

    // White capsule thumb (315.5, 102, 16x20)
    Rectangle {
        x: 315.5
        y: 102
        width: 16
        height: 20
        radius: 8
        color: "#ffffff"
        border.width: root.dk ? 0 : 0.5
        border.color: "#e2e2e2"
    }

    Text {
        x: 271
        y: 136
        width: 27
        height: 13
        text: "Min:"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ "opsz": 10 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 300
        y: 127
        width: 47
        height: 27
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                text: root.minSizeText
                onTextEdited: root.minSizeText = text
                font.family: Theme.uiFont
                font.pixelSize: 14
                font.variableAxes: ({ "opsz": 14 })
                color: root.textPrimary
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Reset Sizes (20, 173, 82x20)
    Rectangle {
        x: 20
        y: 173
        width: 82
        height: 20
        radius: 5
        color: resetMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Reset Sizes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: resetMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetSizesClicked()
        }
    }

    // Done (272, 173, 74x20)
    Rectangle {
        x: 272
        y: 173
        width: 74
        height: 20
        radius: 5
        color: doneMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
