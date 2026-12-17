import QtQuick
import Ambrosia

// Reminders New List / Edit List detail sheet, pixel-matched to macOS 26
// Reminders' TTRMListDetailViewController.storyboardc (483×283 pt).
Rectangle {
    id: root

    implicitWidth: 483
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string sheetTitle: "New List"
    property string listName: ""
    property string listType: "Standard"
    property string descriptionText: "Organize using tags and other filters."

    signal listTypeClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color subInk: Theme.dark ? "#d8d8d8" : "#3a3a3a"
    readonly property color divCol: Theme.dark ? "#424242" : "#e2e2e2"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color ctrlInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#3a3a3a" : "#d8d8d8"

    Text {
        x: 20; y: 20; width: 443; height: 17
        text: root.sheetTitle
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text { x: 20; y: 60; text: "Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }

    // Name text field (x=70.5, y=55, w=393.5, h=26, r=6)
    Rectangle {
        x: 70.5; y: 55; width: 393.5; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: parent.height
            text: root.listName
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.listName = text
        }
    }

    Text { x: 23; y: 97; text: "Color:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }

    // Vertical divider between Color and Icon (x=280, y=96, w=1, h=40)
    Rectangle { x: 280; y: 96; width: 1; height: 40; color: root.divCol }

    Text { x: 320; y: 97; text: "Icon:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }

    // Horizontal divider 1 (x=20, y=151.5, w=443, h=1)
    Rectangle { x: 20; y: 151.5; width: 443; height: 1; color: root.divCol }

    Text { x: 20; y: 165; text: "List Type:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }

    // List Type popup (x=87, y=161, w=109.5, h=24, r=6)
    Rectangle {
        x: 87; y: 161; width: 109.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: 78; height: 24
            text: root.listType
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.listTypeClicked()
        }
    }

    Text {
        x: 20; y: 191; width: 443
        text: root.descriptionText
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Horizontal divider 2 (x=20, y=225.5, w=443, h=1)
    Rectangle { x: 20; y: 225.5; width: 443; height: 1; color: root.divCol }

    // Cancel button (x=319, y=243, 66×24, r=6)
    Rectangle {
        x: 319; y: 243; width: 66; height: 24; radius: 6
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    // OK button (x=397, y=243, 66×24, r=6)
    Rectangle {
        x: 397; y: 243; width: 66; height: 24; radius: 6
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
