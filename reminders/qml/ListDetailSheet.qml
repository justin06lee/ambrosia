import QtQuick
import Ambrosia

// Reminders New List / Edit List detail sheet, pixel-matched to macOS 27.3
// Reminders' TTRMListDetailViewController.storyboardc (483×283 pt).
Rectangle {
    id: root

    implicitWidth: 483
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool matchNib: false
    color: root.dark ? "#242222" : "#ffffff"

    property string sheetTitle: "New List"
    property string listName: ""
    onListNameChanged: if (listNameInput.text !== listName) listNameInput.text = listName
    property string listType: "Standard"
    property string descriptionText: "Organize using tags and other filters."
    property color badgeColor: "#0433ff"

    signal listTypeClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color subInk: root.dark ? "#dadada" : "#515151"
    readonly property color divCol: root.dark ? "#474646" : "#eaeaea"
    readonly property color ctrlFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: root.dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        x: 19.5; y: 20.5; width: 443; height: 17
        text: root.sheetTitle
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text { x: 19.5; y: 60.5; text: "Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    // Name text field (x=69.5, y=55, w=394.5, h=26, r=7)
    Rectangle {
        x: 69.5; y: 55; width: 394.5; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: listNameInput
            x: 8; y: 0; width: parent.width - 16; height: parent.height
            text: root.listName
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.listName = text
        }
    }

    Text { x: 22.5; y: 97; text: "Color:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    // Vertical divider between Color and Icon (x=279, y=96, w=1, h=40)
    Rectangle { x: 279; y: 96; width: 1; height: 40; color: root.divCol }

    Text { x: 319; y: 96.5; text: "Icon:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    // Icon badge wells (x=361 & x=409, y=96, 40×40 circles)
    Rectangle { visible: !root.matchNib; x: 361; y: 96; width: 40; height: 40; radius: 20; color: root.badgeColor }
    Rectangle { visible: !root.matchNib; x: 409; y: 96; width: 40; height: 40; radius: 20; color: root.badgeColor }

    // Horizontal divider 1 (x=20, y=151.5, w=443, h=1)
    Rectangle { x: 20; y: 151.5; width: 443; height: 1; color: root.divCol }

    Text { x: 20; y: 165.5; text: "List Type:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    // List Type popup (x=87, y=161, w=109.5, h=24, r=7)
    Rectangle {
        x: 87; y: 161; width: 109.5; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0.5; width: 78; height: 24
            text: root.listType
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
        x: 20; y: 190; width: 443
        text: root.descriptionText
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Horizontal divider 2 (x=20, y=225.5, w=443, h=1)
    Rectangle { x: 20; y: 225.5; width: 443; height: 1; color: root.divCol }

    // Cancel button (x=319, y=243, 66×24, r=7)
    Rectangle {
        x: 319; y: 243; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    // OK button (x=397, y=243, 66×24, r=7)
    Rectangle {
        x: 397; y: 243; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
