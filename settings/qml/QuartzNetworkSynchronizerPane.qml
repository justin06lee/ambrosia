// QuartzNetworkSynchronizerPane.qml — Quartz Composer Network Synchronizer inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCNetworkSynchronizerUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int udpMode: 0
    property string ip0: ""
    property string ip1: ""
    property string ip2: ""
    property string ip3: ""
    property string portNumber: ""
    property string maxFrequency: ""

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardSep: dark ? "#454343" : "#dedede"
    readonly property color radioOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color radioOnBg: dark ? "#484646" : "#d5d5d5"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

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
        x: 17; y: 18; width: 266; height: 160; radius: 10
        color: root.cardBg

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

        OctetField { x: 34; y: 53; text: root.ip0; onEdited: function(v) { root.ip0 = v } }
        Text { x: 67; y: 57; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 74; y: 53; text: root.ip1; onEdited: function(v) { root.ip1 = v } }
        Text { x: 107; y: 57; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 114; y: 53; text: root.ip2; onEdited: function(v) { root.ip2 = v } }
        Text { x: 147; y: 57; width: 8; text: "."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelBold }
        OctetField { x: 154; y: 53; text: root.ip3; onEdited: function(v) { root.ip3 = v } }

        Rectangle { x: 12; y: 90.5; width: 238; height: 1; color: root.cardSep }

        // Port Number (abs label 73..154 y=121, field x=158 y=117 w=45 h=21)
        Text {
            x: 56; y: 103; width: 81
            horizontalAlignment: Text.AlignRight
            text: "Port Number:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Rectangle {
            x: 141; y: 99; width: 45; height: 21; radius: 5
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

        // Max Frequency (abs label 63..162 y=146, field x=165 y=142 w=38 h=21, Hz x=207)
        Text {
            x: 46; y: 128; width: 99
            horizontalAlignment: Text.AlignRight
            text: "Max Frequency:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Rectangle {
            x: 148; y: 124; width: 38; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.maxFrequency
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelBold
                onTextEdited: root.maxFrequency = text
            }
        }
        Text {
            x: 192; y: 128
            text: "Hz"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
    }
}
