// macOS 27.3 Directory Utility New Attribute sheet (DirectoryEditor).
// Pixel-matched against macOS 27.3 DefaultDirEditorPlugin-win-433x135 (433×135 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 433
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    property string attributeType: "Native"
    property var attributeTypes: ["Native", "Standard", "Custom"]
    property string attributeName: ""

    signal cancelled()
    signal accepted(string attributeType, string attributeName)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color textColor: dark ? "#e5e5e5" : "#303030"
    readonly property color controlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    onDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 15
        text: "New attribute of type:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        renderType: Text.NativeRendering
    }

    // Type popup button (x:159.5 y:20 w:253.5 h:20)
    Rectangle {
        id: typePopup
        x: 159.5
        y: 13
        width: 253.5
        height: 20
        radius: 5
        color: popupArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.controlFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.attributeType
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevronCanvas
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            property color ink: root.textColor
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink.toString()
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 4.6)
                ctx.lineTo(6.0, 2.0)
                ctx.lineTo(8.8, 4.6)
                ctx.moveTo(3.2, 7.6)
                ctx.lineTo(6.0, 10.2)
                ctx.lineTo(8.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popupArea
            anchors.fill: parent
            onClicked: {
                var idx = root.attributeTypes.indexOf(root.attributeType)
                root.attributeType = root.attributeTypes[(idx + 1) % root.attributeTypes.length]
            }
        }
    }

    // Attribute name field (x:158.5 y:46 w:255.5 h:26)
    Rectangle {
        x: 158.5
        y: 39
        width: 255.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.attributeName
            onTextEdited: root.attributeName = text
            color: root.labelColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true
        }
    }

    // Cancel button (x:269 y:91 w:66 h:24)
    Rectangle {
        x: 269
        y: 84
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (x:347 y:91 w:66 h:24)
    Rectangle {
        x: 347
        y: 84
        width: 66
        height: 24
        radius: 6
        color: okArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.controlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted(root.attributeType, root.attributeName)
        }
    }
}
