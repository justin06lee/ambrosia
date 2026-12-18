// NotesShareExtensionSheet.qml — macOS 26 Notes Share Extension sheet
// Nib: Notes.app/ICSEMacViewController-view-468x272 (468x272)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 468
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string noteTitle: ""
    property string noteBody: ""
    property string searchText: ""
    signal cancelClicked()
    signal saveClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#dddddd"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color phInk: Theme.dark ? "#8e8e93" : "#86868b"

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
