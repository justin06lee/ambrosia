// SyncResetConfirmSheet.qml — macOS 27.3 Sync Services reset confirmation sheet
// Nib: SyncServicesUI.framework/Airbag-win-494x198 (494x198)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 494
    implicitHeight: 198
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string titleText: ""
    property string bodyText: ""
    signal cancelClicked()
    signal resetClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Text {
        visible: root.titleText.length > 0
        x: 44; y: 20; width: 428
        wrapMode: Text.WordWrap
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelInk
    }

    Text {
        visible: root.bodyText.length > 0
        x: 44; y: 63; width: 428
        wrapMode: Text.WordWrap
        text: root.bodyText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
    }

    Rectangle {
        x: 316; y: 158; width: 82; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 398; y: 158; width: 82; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Reset"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.resetClicked() }
    }
}
