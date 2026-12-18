// macOS 26 Directory Utility New Attribute sheet (DirectoryEditor).
// Pixel-matched against macOS 26 DefaultDirEditorPlugin-win-433x128 (433×135 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 433
    implicitHeight: 135
    width: implicitWidth
    height: implicitHeight

    property string attributeType: "Native"
    property var attributeTypes: ["Native", "Standard", "Custom"]
    property string attributeName: ""

    signal cancelled()
    signal accepted(string attributeType, string attributeName)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color controlFill: dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    onDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 22
        text: "New attribute of type:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Type popup button (x:159.5 y:20 w:253.5 h:20)
    Rectangle {
        id: typePopup
        x: 159.5
        y: 20
        width: 253.5
        height: 20
        radius: 5
        color: popupArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.attributeType
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: chevronCanvas
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.textColor.toString()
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
        y: 46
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
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Cancel button (x:269 y:91 w:66 h:24)
    Rectangle {
        x: 269
        y: 91
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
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
        y: 91
        width: 66
        height: 24
        radius: 6
        color: okArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted(root.attributeType, root.attributeName)
        }
    }
}
