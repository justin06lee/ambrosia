// AirPortBaseSummaryPane.qml — macOS 27.3 Golden Gate AirPort Utility Base Station Summary pane
// Nib: AirPort Utility.app/AUSummaryViewController-view-520x458 (520x458)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 520
    implicitHeight: 458
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string modelText: ""
    property string serialText: ""
    property string versionText: ""
    property string ethernetText: ""
    property string wifi24Text: ""
    property string wifi5Text: ""
    signal updateFirmwareClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    readonly property var rows: [
        { k: "Model:", y: 21, v: root.modelText },
        { k: "Serial Number:", y: 46, v: root.serialText },
        { k: "Version:", y: 71, v: root.versionText },
        { k: "Ethernet:", y: 96, v: root.ethernetText },
        { k: "Wi-Fi (2.4GHz):", y: 121, v: root.wifi24Text },
        { k: "Wi-Fi (5GHz):", y: 146, v: root.wifi5Text }
    ]

    Repeater {
        model: root.rows
        Item {
            required property var modelData
            Text {
                x: 17; y: modelData.y; width: 183; height: 17
                text: modelData.k
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Medium
                color: root.labelInk
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                visible: modelData.v.length > 0
                x: 205; y: modelData.y; width: 150; height: 17
                text: modelData.v
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    Rectangle {
        x: 359; y: 70; width: 147; height: 24; radius: 7
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Update Firmware"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.updateFirmwareClicked()
        }
    }
}
