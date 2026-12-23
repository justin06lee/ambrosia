// NotesShareExtensionSheet.qml — macOS 27.3 Notes Share Extension sheet
// Nib: Notes.app/ICSEMacViewController-view-468x272 (468x272)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 468
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string noteTitle: ""
    property string noteBody: ""
    property string searchText: ""
    signal cancelClicked()
    signal saveClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color wellBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color phInk: dark ? "#a6a5a5" : "#828282"

    onDarkChanged: searchIcon.requestPaint()

    Text {
        x: 0; y: 11; width: 468; height: 17
        text: "Notes"
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle { x: 0; y: 39; width: 468; height: 1; color: root.sepColor }

    // Title text view frame
    Rectangle {
        x: 11; y: 54; width: 337; height: 24
        color: root.color
        border.width: 1
        border.color: root.wellBorder
        TextInput {
            anchors.fill: parent
            anchors.margins: 4
            text: root.noteTitle
            onTextChanged: root.noteTitle = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Body text view frame
    Rectangle {
        x: 11; y: 147; width: 446; height: 32
        color: root.color
        border.width: 1
        border.color: root.wellBorder
        TextInput {
            anchors.fill: parent
            anchors.margins: 4
            text: root.noteBody
            onTextChanged: root.noteBody = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Rectangle { x: 0; y: 190; width: 468; height: 1; color: root.sepColor }

    Text {
        x: 20; y: 203.5; width: 95; height: 16
        text: "Choose Note:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle { x: 0; y: 231; width: 468; height: 1; color: root.sepColor }

    // Pill Search field
    Rectangle {
        x: 19; y: 239.5; width: 162; height: 26; radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchIcon
            x: 8; y: 6; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.phInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.2, 0, Math.PI * 2)
                ctx.moveTo(9.0, 9.0)
                ctx.lineTo(12.5, 12.5)
                ctx.stroke()
            }
            Connections {
                target: Theme
                function onDarkChanged() { searchIcon.requestPaint() }
            }
        }

        Text {
            visible: root.searchText.length === 0
            x: 25; y: 0; width: parent.width - 32; height: parent.height
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.phInk
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            x: 25; y: 0; width: parent.width - 32; height: parent.height
            text: root.searchText
            onTextChanged: root.searchText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Rectangle {
        x: 306; y: 240.5; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 382; y: 240.5; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }
}
