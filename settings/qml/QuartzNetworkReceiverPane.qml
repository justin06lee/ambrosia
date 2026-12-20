// QuartzNetworkReceiverPane.qml — Quartz Composer Network Receiver inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCNetworkReceiverUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int udpMode: 0 // 0=UDP Broadcast, 1=UDP Multicast
    property string ip0: ""
    property string ip1: ""
    property string ip2: ""
    property string ip3: ""
    property string portNumber: ""

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color cardSep: dark ? "#4e4d4d" : "#e4e4e4"
    readonly property color radioOffBg: dark ? "#484747" : "#e5e5e5"
    readonly property color radioOnBg: dark ? "#525151" : "#dddddd"
    readonly property color radioDot: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color fieldBg: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#474646" : "#dbdbdb"
    readonly property color labelBold: dark ? "#e5e5e5" : "#262626"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    component OctetField: Rectangle {
        id: fld
        property string text: ""
        signal edited(string v)
        width: 32; height: 21; radius: 5
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: fld.text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: fld.edited(text)
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 28; y: 6
        text: "Network Communication"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 135; radius: 10
        color: root.cardBg

        // Radio buttons (abs x=31, y=31/51 -> rel x=14, y=13/33)
        Repeater {
            model: ["UDP Broadcast", "UDP Multicast"]
            delegate: Item {
                id: rRow
                required property int index
                required property string modelData
                readonly property bool selected: root.udpMode === index
                x: 14; y: 13 + index * 20; width: 120; height: 14

                Rectangle {
                    x: 0; y: 0; width: 14; height: 14; radius: 7
                    color: rRow.selected ? root.radioOnBg : root.radioOffBg
                    Rectangle {
                        visible: rRow.selected
                        anchors.centerIn: parent
                        width: 4; height: 4; radius: 2
                        color: root.radioDot
                    }
                }
                Text {
                    x: 18; y: 0
                    text: rRow.modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.udpMode = rRow.index
                }
            }
        }

        // 4 IPv4 octet fields (abs x=51,91,131,171 y=71 -> rel x=34,74,114,154 y=53)
        OctetField { x: 34; y: 53; text: root.ip0; onEdited: function(v) { root.ip0 = v } }
        Text { x: 67; y: 57; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 74; y: 53; text: root.ip1; onEdited: function(v) { root.ip1 = v } }
        Text { x: 107; y: 57; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 114; y: 53; text: root.ip2; onEdited: function(v) { root.ip2 = v } }
        Text { x: 147; y: 57; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 154; y: 53; text: root.ip3; onEdited: function(v) { root.ip3 = v } }

        // Divider (abs y=108.5 -> rel y=90.5)
        Rectangle { x: 12; y: 90.5; width: 238; height: 1; color: root.cardSep }

        // Port Number (abs label x=50 y=121, field x=135 y=117 w=45 h=21 -> rel x=33/118, y=103/99)
        Text {
            x: 35; y: 103
            text: "Port Number:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Rectangle {
            x: 118; y: 99; width: 45; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.portNumber
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelBold
                onTextEdited: root.portNumber = text
            }
        }
    }
}
