import QtQuick
import Ambrosia

// Preview Settings General preference pane, pixel-matched to macOS 27.3
// Preview's PVPreferences.nib General tab (500×133 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 133
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property color windowBackground: "#929292"
    property bool addNameToAnnotations: true
    property string authorName: ""
    onAuthorNameChanged: if (authorInput.text !== authorName) authorInput.text = authorName

    signal backgroundColorClicked()
    signal resetClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color wellOuter: dark ? "#3f3e3e" : "#ebebeb"
    readonly property color wellInnerBorder: dark ? "#b0b0b0" : "#727272"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? Theme.accent.bg : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        x: 55; y: 25.5; width: 140; height: 16
        text: "Window background:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Color well pill (x=203, y=20, w=46, h=26, r=13; inner 40×20, r=10)
    Rectangle {
        x: 203; y: 20; width: 46; height: 26; radius: 13
        color: root.wellOuter

        Rectangle {
            x: 3; y: 3; width: 40; height: 20; radius: 10
            color: root.windowBackground
            border.width: 1
            border.color: root.wellInnerBorder
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.backgroundColorClicked()
        }
    }

    // Reset button (x=269, y=21, w=58.5, h=24, r=7)
    Rectangle {
        x: 269; y: 21; width: 58.5; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Reset"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetClicked()
        }
    }

    Text {
        x: 95; y: 69.5; width: 99.5; height: 16
        text: "Annotations:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 203; y: 69; width: 200; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.addNameToAnnotations ? root.checkOnFill : root.checkOffFill

            Canvas {
                visible: root.addNameToAnnotations
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: "Add name to annotations"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addNameToAnnotations = !root.addNameToAnnotations
        }
    }

    Text {
        x: 194.5; y: 93.5; width: 48; height: 16
        text: "Name:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 249.5; y: 88; width: 158; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: authorInput
            x: 8; y: 0; width: parent.width - 16; height: parent.height
            text: root.authorName
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.authorName = text
        }
    }
}
