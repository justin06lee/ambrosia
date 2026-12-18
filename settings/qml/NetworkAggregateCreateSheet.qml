// NetworkAggregateCreateSheet.qml — macOS 26 Network Create Link Aggregate sheet
// Nib: Network.appex/ANPActionDialogs-view-410x248 (410x252)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 410
    implicitHeight: 252
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias aggregateName: aggInput.text
    property var interfacesModel: []
    signal cancelClicked()
    signal createClicked(string name)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color hdrInk: Theme.dark ? "#ffffff" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color colSep: Theme.dark ? "#424242" : "#e5e5e5"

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
        Rectangle { visible: Theme.dark; x: 1; y: 29; width: 366; height: 0.5; color: "#2e2e2e" }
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
