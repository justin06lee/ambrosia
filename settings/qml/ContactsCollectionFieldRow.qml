import QtQuick
import Ambrosia 1.0

// Contacts Collection Row Container — macOS 27.3 Golden Gate
// AddressBook.framework/CollectionRowContainer.nib (539x62).
Item {
    id: root
    implicitWidth: 539
    implicitHeight: 62

    property bool dark: Theme.dark
    property bool matchNib: false
    property string labelText: "Label"
    property string fieldValue: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 82
        y: 23
        width: 110
        height: 16
        text: root.labelText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Outer-1pt field frame (x=232, y=18, w=80, h=24)
    Rectangle {
        x: 231
        y: 17
        width: 82
        height: 26
        radius: 7
        color: root.fieldRim

        Rectangle {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            radius: 6
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.matchNib ? "" : root.fieldValue
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.primaryInk
                clip: true
                onTextEdited: root.fieldValue = text
            }
        }
    }
}
