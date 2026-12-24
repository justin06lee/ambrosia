import QtQuick
import Ambrosia

// AppKit Typography & Character Styles Inspector (AppKit.framework/NSFontOptionsPanel.nib, 324x357).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 324
    implicitHeight: 357
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property string fontNameText: "System Font Text"
    property int strokeMode: 0
    property int underlineStyle: 0
    property int strikeStyle: 0
    property color swatchBlue: "#1537ff"

    signal fontClicked()
    signal stylesClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color wellOuter: dk ? "#393838" : "#e6e6e6"
    readonly property color wellInnerRim: dk ? "#3557ff" : "#0017df"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: matchNib ? (dk ? "#424141" : "#dbdbdb") : "#017aff"
    readonly property color cbDot: matchNib ? textControl : "#ffffff"
    readonly property color trackFilled: dk ? "#545454" : "#c5c5c5"
    readonly property color trackUnfilled: dk ? "#393838" : "#e6e6e6"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component PillWell: Rectangle {
        width: 50
        height: 25
        radius: 12.5
        color: root.wellOuter

        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: 9.5
            color: root.wellInnerRim

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 8.5
                color: root.swatchBlue
            }
        }
    }

    component SmallCheck: Item {
        property string label: ""
        property bool checked: false
        height: 14
        width: 125

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.cbOn : root.cbOff
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.checked = !parent.checked
        }
    }

    component SmallSlider: Item {
        property real knobX: 57.5
        height: 14

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 4
            radius: 2
            color: root.trackUnfilled
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(0, parent.parent.knobX + 8)
                height: 4
                radius: 2
                color: root.trackFilled
            }
        }

        Rectangle {
            x: parent.knobX
            y: 0
            width: 17.5
            height: 14
            radius: 7
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#e2e2e2"
        }
    }

    component SmallRadio: Item {
        property string label: ""
        property bool selected: false
        signal chosen()
        height: 14
        width: 96

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 7
            color: parent.selected ? root.cbOn : root.cbOff

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.cbDot
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.chosen()
        }
    }

    // Header: System Font Text + Font…
    Text {
        x: 7
        y: 7
        width: 240
        height: 14
        text: root.fontNameText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 261.5
        y: 4
        width: 52.5
        height: 20
        radius: 5
        color: fontMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "Font..." : "Font…"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: fontMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.fontClicked()
        }
    }

    // Text & Background color wells + Styles pull-down
    PillWell { x: 10; y: 27 }
    Text { x: 10; y: 53; width: 50; height: 14; text: "Text"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.textPrimary; horizontalAlignment: Text.AlignHCenter; renderType: Text.NativeRendering }

    PillWell { x: 83; y: 27 }
    Text { x: 74.5; y: 53; width: 67; height: 14; text: "Background"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.textPrimary; horizontalAlignment: Text.AlignHCenter; renderType: Text.NativeRendering }

    Rectangle {
        x: 181
        y: 29.5
        width: 133
        height: 20
        radius: 5
        color: styMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.verticalCenter: parent.verticalCenter
            text: "Styles"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 6
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 1.8)
                ctx.lineTo(4.0, 4.4)
                ctx.lineTo(6.5, 1.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: styMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.stylesClicked()
        }
    }

    Rectangle { x: 10; y: 74.5; width: 304; height: 1; color: root.ruleColor }

    // 4 Sliders: Tighten/Loosen, Condense/Expand, Raise/Lower, Slant
    SmallCheck { x: 13; y: 84; label: "Tighten/Loosen" }
    SmallSlider { x: 181; y: 84; width: 133; knobX: 57.5 }

    SmallCheck { x: 13; y: 108; label: "Condense/Expand" }
    SmallSlider { x: 181; y: 108; width: 133; knobX: 57.5 }

    SmallCheck { x: 13; y: 132; label: "Raise/Lower" }
    SmallSlider { x: 181; y: 132; width: 133; knobX: 57.5 }

    SmallCheck { x: 13; y: 156; label: "Slant" }
    SmallSlider { x: 181; y: 156; width: 133; knobX: 57.5 }

    // Shadow + 3 compact sliders
    SmallCheck { x: 13; y: 180; label: "Shadow"; width: 65 }
    SmallSlider { x: 80.5; y: 180; width: 72; knobX: 27.0 }
    SmallSlider { x: 160.5; y: 180; width: 72.5; knobX: 27.5 }
    SmallSlider { x: 241.0; y: 180; width: 72; knobX: 0.0 }

    // Fill Interior / Stroke Outline / Both radios
    SmallRadio { x: 11; y: 200; label: "Fill Interior"; selected: root.strokeMode === 0; onChosen: root.strokeMode = 0 }
    SmallRadio { x: 114; y: 200; label: "Stroke Outline"; selected: root.strokeMode === 1; onChosen: root.strokeMode = 1 }
    SmallRadio { x: 217; y: 200; label: "Both"; selected: root.strokeMode === 2; onChosen: root.strokeMode = 2 }

    // Outline row
    Text { x: 13; y: 220.5; height: 14; text: "Outline"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    PillWell { x: 64; y: 215 }
    SmallSlider { x: 182; y: 220.5; width: 133; knobX: 57.5 }

    Rectangle { x: 9; y: 247.5; width: 304; height: 1; color: root.ruleColor }

    // Bottom columns: Underline & Strikethrough
    component DecorationColumn: Item {
        property string heading: ""
        property int mode: 0
        signal modePicked(int idx)
        y: 257
        width: 152
        height: 95

        Text { x: 2; y: 0; height: 14; text: parent.heading; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }

        SmallRadio { x: 2; y: 14; width: 60; label: "None"; selected: parent.mode === 0; onChosen: parent.modePicked(0) }
        SmallRadio { x: 2; y: 28; width: 60; label: "Single"; selected: parent.mode === 1; onChosen: parent.modePicked(1) }
        SmallRadio { x: 2; y: 42; width: 60; label: "Double"; selected: parent.mode === 2; onChosen: parent.modePicked(2) }
        SmallRadio { x: 2; y: 56; width: 60; label: "Thick"; selected: parent.mode === 3; onChosen: parent.modePicked(3) }

        PillWell { x: 66; y: 14 }
        SmallCheck { x: 66; y: 53; width: 70; label: "By word" }

        Rectangle {
            x: 2
            y: 75
            width: 110
            height: 20
            radius: 5
            color: root.ctrlFill

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                text: "Solid"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textControl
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
                    ctx.moveTo(2.0, 3.8); ctx.lineTo(4.5, 1.5); ctx.lineTo(7.0, 3.8)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(2.0, 6.2); ctx.lineTo(4.5, 8.5); ctx.lineTo(7.0, 6.2)
                    ctx.stroke()
                }
            }
        }
    }

    DecorationColumn { x: 9; heading: "Underline"; mode: root.underlineStyle; onModePicked: function(i) { root.underlineStyle = i } }
    DecorationColumn { x: 165; heading: "Strikethrough"; mode: root.strikeStyle; onModePicked: function(i) { root.strikeStyle = i } }
}
