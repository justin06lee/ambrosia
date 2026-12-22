import QtQuick
import Ambrosia 1.0

// Bluetooth Setup Assistant auto-pairing window matched to macOS 27.3
// BluetoothSetupAssistant.app/AutoPairWindowController.nib (523x465).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string statusHeading: "Searching for Bluetooth keyboard or mouse…"
    property bool continueEnabled: false

    default property alias pairingContent: pairingContainer.data

    signal continueClicked()

    implicitWidth: 523
    implicitHeight: 465
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnDisBg: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisInk: dark ? "#676666" : "#aeaeae"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Rounded NSBox card (x=16, y=13, w=491, h=404, r=10)
    Rectangle {
        x: 16
        y: 13
        width: 491
        height: 404
        radius: 10
        color: root.cardBg

        Text {
            x: 16
            y: 15
            width: parent.width - 32
            height: 17
            text: root.matchNib ? "<Do Not loc>" : root.statusHeading
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: root.primaryInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Item {
            id: pairingContainer
            x: 0
            y: 40
            width: parent.width
            height: parent.height - 40
            clip: true
        }
    }

    // Continue button (disabled by default in nib)
    Rectangle {
        x: 428.5
        y: 425
        width: 78.5
        height: 24
        radius: 6
        color: !root.continueEnabled
            ? root.btnDisBg
            : (contMa.containsMouse ? root.btnHover : root.btnBg)

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.continueEnabled ? root.btnInk : root.btnDisInk
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            enabled: root.continueEnabled
            hoverEnabled: true
            cursorShape: root.continueEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.continueClicked()
        }
    }
}
