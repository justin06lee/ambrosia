// macOS 27.3 System Settings ▸ Network ▸ Manage Virtual Interfaces sheet.
// Pixel-matched against macOS 27.3 ANPActionDialogs-view-410x285 (410×289 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 410
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight

    property var interfaces: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested(int index)
    signal editRequested(int index)
    signal canceled()
    signal accepted()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#242424"
    readonly property color tblBorder: dark ? "#414040" : "#eaeaea"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrVLine: dark ? "#414141" : "#e5e5e5"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Virtual interfaces table (x:20 y:20 w:370 h:191)
    Rectangle {
        id: tableBox
        x: 20
        y: 20
        width: 370
        height: 191
        color: root.tblFill
        border.color: root.tblBorder
        border.width: 1

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.hdrLine
        }
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: "#343434"
        }

        // Column vertical dividers at table-relative x = 228 (abs 248) and x = 339 (abs 359)
        Rectangle {
            x: 228
            y: 7.5
            width: 1
            height: 14.5
            color: root.hdrVLine
        }
        Rectangle {
            x: 339
            y: 7.5
            width: 1
            height: 14.5
            color: root.hdrVLine
        }

        Text {
            x: 11.5
            y: 8.5
            text: "Interface"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        Text {
            x: 234.5
            y: 8.5
            text: "BSD Name"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        ListView {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true
            model: root.interfaces
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex ? Theme.accent : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                }
                Text {
                    x: 234
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.bsdName || ""
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Bottom small-square gradient toolbar (x:20 y:210 w:370 h:21)
    Canvas {
        id: barCanvas
        x: 20
        y: 210
        width: 370
        height: 21
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var d = root.dark
            // Banded vertical fill matching CoreGraphics sRGB ramp exactly
            var bands = d ? [
                [1.0, 2.0, "#4e4d4d"],
                [3.0, 3.0, "#4d4c4c"],
                [6.0, 2.0, "#4c4b4b"],
                [8.0, 2.0, "#4b4949"],
                [10.0, 2.0, "#494949"],
                [12.0, 2.5, "#494848"],
                [14.5, 2.0, "#484747"],
                [16.5, 3.5, "#474646"]
            ] : [
                [1.0, 2.0, "#fafafa"],
                [3.0, 4.5, "#f9f9f9"],
                [7.5, 3.0, "#f8f8f8"],
                [10.5, 3.5, "#f7f7f7"],
                [14.0, 4.0, "#f6f6f6"],
                [18.0, 2.0, "#f5f5f5"]
            ]
            for (var i = 0; i < bands.length; i++) {
                ctx.fillStyle = bands[i][2]
                ctx.fillRect(1, bands[i][0], width - 2, bands[i][1])
            }
            // Outer rims
            ctx.fillStyle = d ? "#787878" : "#b4b4b4"
            ctx.fillRect(0, 0, width, 1)
            ctx.fillStyle = d ? "#676666" : "#b4b4b4"
            ctx.fillRect(0, height - 1, width, 1)
            ctx.fillRect(0, 1, 1, height - 2)
            ctx.fillRect(width - 1, 1, 1, height - 2)
            // Internal vertical dividers at rel x = 25, 50, 75
            ctx.fillStyle = d ? "#919191" : "#b4b4b4"
            ctx.fillRect(25, 1, 1, height - 2)
            ctx.fillRect(50, 1, 1, height - 2)
            ctx.fillRect(75, 1, 1, height - 2)

            // Icons: + (rel x=8..18.5 y=5..15.5), - (rel x=33..43.5 y=9.5..11), edit pencil (rel x=58..68 y=5.5..15.5)
            ctx.fillStyle = d ? "#e5e5e5" : "#242424"
            // Plus
            ctx.fillRect(8.0, 9.5, 10.5, 1.5)
            ctx.fillRect(12.5, 5.0, 1.5, 10.5)
            // Minus
            ctx.fillRect(33.0, 9.5, 10.5, 1.5)
            // Pencil (diagonal nib pointing bottom-left)
            ctx.beginPath()
            ctx.moveTo(58.0, 15.5)
            ctx.lineTo(58.8, 12.2)
            ctx.lineTo(64.5, 6.5)
            ctx.lineTo(66.9, 8.9)
            ctx.lineTo(61.2, 14.6)
            ctx.closePath()
            ctx.fill()
            // Pencil eraser cap
            ctx.beginPath()
            ctx.moveTo(65.3, 5.7)
            ctx.lineTo(66.4, 4.6)
            ctx.lineTo(68.8, 7.0)
            ctx.lineTo(67.7, 8.1)
            ctx.closePath()
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { barCanvas.requestPaint() }
        }

        MouseArea {
            x: 1; y: 1; width: 24; height: 19
            onClicked: root.addRequested()
        }
        MouseArea {
            x: 26; y: 1; width: 24; height: 19
            onClicked: root.removeRequested(root.selectedIndex)
        }
        MouseArea {
            x: 51; y: 1; width: 24; height: 19
            onClicked: root.editRequested(root.selectedIndex)
        }
    }

    // Cancel button (x:246 y:246 w:70 h:24)
    Rectangle {
        x: 246
        y: 246
        width: 70
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Done button (x:328 y:246 w:62 h:24)
    Rectangle {
        x: 328
        y: 246
        width: 62
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
