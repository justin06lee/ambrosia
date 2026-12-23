// macOS 27.3 Reminders New List sheet — pixel-matched to
// Reminders_TTRMListDetailViewController_TTRMListDetailViewController-view-483x283
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 483
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string listName: ""
    property string listType: "Standard"
    property var listTypes: ["Standard", "Groceries", "Smart List"]

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color subLabelColor: dark ? "#dad9d9" : "#515151"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 120
        height: 16
        text: "New List"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18
        y: 60
        width: 41.5
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Name text field (71.5,56 391.5x24 -> outer 1pt border 70.5,55 393.5x26, r: 7)
    Rectangle {
        x: 70.5
        y: 55
        width: 393.5
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 5
            width: parent.width - 12
            height: 16
            text: root.listName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.listName = text
        }
    }

    Text {
        x: 18
        y: 96
        width: 41.5
        height: 16
        text: "Color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Vertical divider between Color and Icon (280,96 1x40)
    Rectangle {
        x: 280
        y: 96
        width: 1
        height: 40
        color: root.sepColor
    }

    Text {
        x: 320.5
        y: 96
        width: 40
        height: 16
        text: "Icon:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Horizontal separator 1 (20,151.5 443x1)
    Rectangle {
        x: 20
        y: 151.5
        width: 443
        height: 1
        color: root.sepColor
    }

    Text {
        x: 20
        y: 165
        width: 63
        height: 16
        text: "List Type:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // List Type popup (87,161 109.5x24, r: 6)
    Rectangle {
        x: 87
        y: 161
        width: 109.5
        height: 24
        radius: 6
        color: ltMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12
            y: 0
            width: parent.width - 30
            height: parent.height
            text: root.listType
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: ltChev
            x: parent.width - 18
            y: 5
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2)
                ctx.lineTo(6.0, 2.4)
                ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8)
                ctx.lineTo(6.0, 11.6)
                ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { ltChev.requestPaint() }
            }
        }

        MouseArea {
            id: ltMa
            anchors.fill: parent
            onClicked: {
                var idx = root.listTypes.indexOf(root.listType)
                root.listType = root.listTypes[(idx + 1) % root.listTypes.length]
            }
        }
    }

    Text {
        x: 20
        y: 189
        width: 443
        height: 14
        text: "Organize using tags and other filters."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.subLabelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Horizontal separator 2 (20,225.5 443x1)
    Rectangle {
        x: 20
        y: 225.5
        width: 443
        height: 1
        color: root.sepColor
    }

    // Cancel button (319,243 66x24, r: 6)
    Rectangle {
        x: 319
        y: 243
        width: 66
        height: 24
        radius: 6
        color: nlCancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            id: nlCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (397,243 66x24, r: 6)
    Rectangle {
        x: 397
        y: 243
        width: 66
        height: 24
        radius: 6
        color: nlOkMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            id: nlOkMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
