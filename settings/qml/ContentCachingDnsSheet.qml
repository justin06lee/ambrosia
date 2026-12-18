// ContentCachingDnsSheet.qml — macOS 26 Content Caching DNS TXT Record configuration sheet
// Nib: SharingPrefsExtension.appex/ContentCaching-win-450x244 (450x244)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    // 0 = BIND, 1 = Windows
    property int dnsType: 0
    property alias txtRecord: txtEdit.text
    signal doneClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color radioOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color radioOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioDotInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#dddddd"

    Text {
        x: 18; y: 20; width: 84; height: 16
        text: "DNS Type:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 0: BIND
    Rectangle {
        x: 108; y: 20; width: 16; height: 16; radius: 8
        color: root.dnsType === 0 ? root.radioOnFill : root.radioOffFill
        Rectangle { visible: root.dnsType === 0; anchors.centerIn: parent; width: 5.5; height: 5.5; radius: 2.75; color: root.radioDotInk }
    }
    Text { x: 130; y: 20; height: 16; text: "BIND"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk; verticalAlignment: Text.AlignVCenter }
    MouseArea { x: 108; y: 18; width: 80; height: 18; onClicked: root.dnsType = 0 }

    // Radio 1: Windows
    Rectangle {
        x: 108; y: 38; width: 16; height: 16; radius: 8
        color: root.dnsType === 1 ? root.radioOnFill : root.radioOffFill
        Rectangle { visible: root.dnsType === 1; anchors.centerIn: parent; width: 5.5; height: 5.5; radius: 2.75; color: root.radioDotInk }
    }
    Text { x: 130; y: 38; height: 16; text: "Windows"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk; verticalAlignment: Text.AlignVCenter }
    MouseArea { x: 108; y: 36; width: 90; height: 18; onClicked: root.dnsType = 1 }

    Text {
        x: 18; y: 70; width: 84; height: 16
        text: "TXT Record:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 108; y: 70; width: 322; height: 88
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1
        Flickable {
            anchors.fill: parent; anchors.margins: 4
            clip: true
            contentWidth: width
            contentHeight: txtEdit.paintedHeight
            TextEdit {
                id: txtEdit
                width: parent.width
                font.family: Theme.uiFont; font.pixelSize: 12
                color: root.labelInk
                wrapMode: TextEdit.Wrap
            }
        }
    }

    Text {
        x: 108; y: 166; width: 322; height: 14
        text: "Copy the TXT record into your network DNS configuration."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 374; y: 200; width: 56; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
