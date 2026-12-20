// macOS 27.3 Rapport Paired Devices Manager sheet — pixel-matched to
// RapportUI_RPPairingManagerUI_macOS_RPPairingManagerViewController-view-468x224
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 468
    implicitHeight: 224
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property var devices: []
    property int selectedIndex: -1

    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#414040" : "#eaeaea"
    readonly property color textColor: dark ? "#e5e5e5" : "#242424"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#474646" : "#e2e2e2"
    readonly property color btnText: dark ? "#e5e5e5" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered paired devices list (20,20 428x151)
    Rectangle {
        x: 20
        y: 20
        width: 428
        height: 151
        color: root.listFill
        border.width: 1
        border.color: root.listBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.devices
            delegate: Rectangle {
                width: parent ? parent.width : 0
                height: 24
                color: index === root.selectedIndex
                    ? (root.dark ? "#2b4d80" : "#0063e1")
                    : "transparent"
                Text {
                    x: 10
                    width: parent.width - 20
                    height: parent.height
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Done button (392,183 56x24, r: 6)
    Rectangle {
        x: 392
        y: 183
        width: 56
        height: 24
        radius: 6
        color: doneMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
