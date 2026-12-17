import QtQuick
import Ambrosia

// Preview Settings General preference pane, pixel-matched to macOS 26
// Preview's PVPreferences.nib General tab (500×133 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 133
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property color windowBackground: "#929292"
    property bool addNameToAnnotations: true
    property string authorName: ""

    signal backgroundColorClicked()
    signal resetClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color ctrlInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color wellOuter: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color wellInnerBorder: Theme.dark ? "#b0b0b0" : "#737373"
    readonly property color checkOffFill: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color checkOnFill: Theme.dark ? "#484848" : "#dbdbdb"
    readonly property color checkOnTick: Theme.dark ? "#dedede" : "#3a3a3a"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#3a3a3a" : "#d8d8d8"

    Text {
        x: 55; y: 25; width: 140; height: 16
        text: "Window background:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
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

    // Reset button (x=269, y=21, w=58.5, h=24, r=6)
    Rectangle {
        x: 269; y: 21; width: 58.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Reset"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetClicked()
        }
    }

    Text {
        x: 95; y: 69; width: 100; height: 16
        text: "Annotations:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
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
            x: 22; y: 0; height: 16
            text: "Add name to annotations"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addNameToAnnotations = !root.addNameToAnnotations
        }
    }

    Text {
        x: 195; y: 93; width: 48; height: 16
        text: "Name:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 249.5; y: 88; width: 158; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: parent.height
            text: root.authorName
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.authorName = text
        }
    }
}
