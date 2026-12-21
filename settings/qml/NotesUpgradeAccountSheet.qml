// NotesUpgradeAccountSheet.qml — macOS 27.3 Notes iCloud Account Upgrade prompt sheet
// Nib: Notes.app/ICSEMacViewController-view-420x134 (420x138)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    signal cancelClicked()
    signal goToNotesClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Text {
        x: 106; y: 16; width: 294; height: 16
        text: "It\u2019s time to upgrade your notes!"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 106; y: 40; width: 294; height: 34
        text: "To share to a note, you\u2019ll need to go to Notes and upgrade your iCloud account."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        wrapMode: Text.WordWrap
        verticalAlignment: Text.AlignTop
    }

    Rectangle {
        x: 225.5; y: 94; width: 66; height: 24; radius: 6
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
        x: 303.5; y: 94; width: 96.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Go to Notes"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.goToNotesClicked()
        }
    }
}
