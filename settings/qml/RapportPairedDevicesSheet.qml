// RapportPairedDevicesSheet.qml — macOS 27.3 Rapport Paired Devices list sheet
// Storyboard: RapportUI.framework/RPPairingManagerUI_macOS.storyboardc:RPPairingManagerWindowController (468x224)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 468
    implicitHeight: 224
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var devices: []

    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color borderColor: dark ? "#3a3939" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    // Bordered alternating zebra paired-devices well
    Rectangle {
        x: 20; y: 20; width: 428; height: 151
        color: root.borderColor

        Rectangle { x: 1; y: 1;   width: 426; height: 44; color: root.rowEven }
        Rectangle { x: 1; y: 45;  width: 426; height: 44; color: root.rowOdd }
        Rectangle { x: 1; y: 89;  width: 426; height: 44; color: root.rowEven }
        Rectangle { x: 1; y: 133; width: 426; height: 17; color: root.rowOdd }

        Repeater {
            model: root.matchNib ? 0 : Math.min(3, root.devices.length)
            Text {
                x: 12; y: 1 + index * 44; width: 404; height: 44
                verticalAlignment: Text.AlignVCenter
                text: root.devices[index]
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelColor
                elide: Text.ElideRight
            }
        }
    }

    Rectangle {
        x: 392; y: 183; width: 56; height: 24; radius: 6
        color: doneMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
