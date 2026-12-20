// ContentCachingDnsSheet.qml — macOS 27.3 Content Caching DNS TXT Record configuration sheet
// Nib: Sharing.appex/ContentCaching.nib (450×244 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    // 0 = BIND, 1 = Windows
    property int dnsType: 0
    property alias txtRecord: txtEdit.text
    signal doneClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color radioOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color radioOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color radioDotInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#414040" : "#eaeaea"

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
        // macOS 27.3 NSScrollView vertical scroller gutter (x=412..428.5)
        Rectangle {
            x: parent.width - 18; y: 1; width: 17; height: parent.height - 2
            color: root.color
        }
        Flickable {
            anchors.fill: parent; anchors.margins: 4; anchors.rightMargin: 20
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
