// NetworkAggregateCreateSheet.qml — macOS 27.3 Network Create Link Aggregate sheet
// Nib: Network.appex/ANPActionDialogs-view-410x248 (410x252)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 410
    implicitHeight: 252
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property alias aggregateName: aggInput.text
    property var interfacesModel: []
    signal cancelClicked()
    signal createClicked(string name)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color hdrInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: dark ? "#383838" : "#e5e5e5"
    readonly property color colSep: dark ? "#424242" : "#e5e5e5"

    Text {
        x: 22; y: 22; width: 109.5; height: 16
        text: "Aggregate Name:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 132.5; y: 19; width: 258.5; height: 24; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            id: aggInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            clip: true
        }
    }

    Text {
        x: 22; y: 52; width: 340; height: 16
        text: "Check the interfaces to include in this aggregate:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Table well (22, 74, 368x120) with Include | Interfaces columns
    Rectangle {
        x: 22; y: 74; width: 368; height: 120
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1
        clip: true

        // Column dividers at window x=94, 358 -> local x=72, 336
        Rectangle { x: 72; y: 7; width: 1; height: 16; color: root.colSep }
        Rectangle { x: 336; y: 7; width: 1; height: 16; color: root.colSep }

        Text {
            x: 20; y: 7; height: 16
            text: "Include"
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
            color: root.hdrInk
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 78; y: 7; height: 16
            text: "Interfaces"
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
            color: root.hdrInk
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { x: 1; y: 28; width: 366; height: 1; color: root.hdrSep }
        Rectangle { x: 1; y: 29; width: 366; height: 0.5; color: root.dark ? "#2e2e2e" : "#e5e5e5" }
    }

    Rectangle {
        x: 239; y: 209; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 321; y: 209; width: 69; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Create"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.createClicked(root.aggregateName) }
    }
}
