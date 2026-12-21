// WifiClientInfoPopover.qml — macOS 27.3 Golden Gate Connected wireless client details popover
// Nib: AirPortUtility.app/AUConnectedClientInfoViewController (292x150)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 292
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string clientName: ""
    property string ipAddress: ""
    property string hardwareAddress: ""
    property string quality: ""
    property string dataRate: ""
    property string rssi: ""
    property string phyMode: ""

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelText: dark ? "#c9c9c9" : "#444444"
    readonly property color valueText: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Repeater {
        model: [
            { key: "name", val: root.clientName, y: 20 },
            { key: "IP address", val: root.ipAddress, y: 36 },
            { key: "hardware address", val: root.hardwareAddress, y: 52 },
            { key: "quality", val: root.quality, y: 68 },
            { key: "data rate", val: root.dataRate, y: 84 },
            { key: "RSSI", val: root.rssi, y: 100 },
            { key: "PHY mode", val: root.phyMode, y: 116 }
        ]
        delegate: Item {
            required property var modelData
            x: 0; y: modelData.y; width: root.width; height: 14
            Text {
                x: 18; y: 0; width: 114; height: 14
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                text: modelData.key
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            Text {
                x: 138; y: 0; width: 136; height: 14
                verticalAlignment: Text.AlignVCenter
                text: modelData.val
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.valueText
            }
        }
    }
}
