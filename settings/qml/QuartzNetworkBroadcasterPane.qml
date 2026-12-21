import QtQuick
import Ambrosia

// Quartz Composer Network Broadcaster Inspector pane (QCNetworkBroadcasterUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework (QCNetworkBroadcasterUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int protocolMode: 0 // 0 UDP Broadcast, 1 UDP Multicast
    property string octet1: ""
    property string octet2: ""
    property string octet3: ""
    property string octet4: ""
    property string portNumber: ""
    property string maxFrequency: ""

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#fbfbfb" : "#050505"
    readonly property color noteText: "#505050"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color divColor: dark ? "#454343" : "#dedede"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color radOffFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color radOnFill: dark ? "#484646" : "#d5d5d5"
    readonly property color radDot: dark ? "#e3e2e2" : "#212121"

    component CardRadio: Item {
        id: cr
        property bool selected: false
        property string label: ""
        signal chosen()
        x: 31; width: 130; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: cr.selected ? root.radOnFill : root.radOffFill
            Rectangle { visible: cr.selected; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radDot }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: cr.label; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: cr.chosen() }
    }

    component OctetField: Rectangle {
        id: of
        property string value: ""
        signal edited(string t)
        y: 71; width: 32; height: 21; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: of.value; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: of.edited(text)
        }
    }

    Text { x: 26; y: 6; text: "Network Communication"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 18; width: 266; height: 214; radius: 10; color: root.cardFill }

    CardRadio { y: 31; label: "UDP Broadcast"; selected: root.protocolMode === 0; onChosen: root.protocolMode = 0 }
    CardRadio { y: 51; label: "UDP Multicast"; selected: root.protocolMode === 1; onChosen: root.protocolMode = 1 }

    OctetField { x: 51;  value: root.octet1; onEdited: function(t) { root.octet1 = t; } }
    Text { x: 85;  y: 75; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    OctetField { x: 91;  value: root.octet2; onEdited: function(t) { root.octet2 = t; } }
    Text { x: 125; y: 75; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    OctetField { x: 131; value: root.octet3; onEdited: function(t) { root.octet3 = t; } }
    Text { x: 165; y: 75; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    OctetField { x: 171; value: root.octet4; onEdited: function(t) { root.octet4 = t; } }

    Rectangle { x: 29; y: 108.5; width: 238; height: 1; color: root.divColor }

    Text { x: 74; y: 121; width: 79; horizontalAlignment: Text.AlignRight; text: "Port Number:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 158; y: 117; width: 45; height: 21; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.portNumber; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.portNumber = text
        }
    }

    Text { x: 56; y: 146; width: 97; horizontalAlignment: Text.AlignRight; text: "Max Frequency:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 158; y: 142; width: 38; height: 21; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.maxFrequency; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.maxFrequency = text
        }
    }
    Text { x: 202; y: 146; text: "Hz"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    Rectangle { x: 29; y: 177.5; width: 238; height: 1; color: root.divColor }

    Text {
        x: 32; y: 187; width: 244
        wrapMode: Text.WordWrap
        text: "A maximum frequency of \"0\" means running\nsynchronously."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.noteText
    }
}
