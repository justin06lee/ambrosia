import QtQuick
import Ambrosia

// Directory Utility BSD Flat File & NIS Configuration sheet, pixel-matched to
// macOS 26 Directory Utility.app BSDComboPanel.nib (495×399 pt).
Rectangle {
    id: root

    implicitWidth: 495
    implicitHeight: 399
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool useBsdLocal: false
    property alias domainName: domainInput.text
    property alias serversText: serversInput.text
    property bool useNisDomain: false

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: Theme.dark ? "#343434" : "#dedede"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color boxBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color divColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    // BSD Local checkbox (40,22)
    Rectangle {
        x: 40; y: 22; width: 16; height: 16; radius: 4.5; color: root.ctrlBg
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useBsdLocal = !root.useBsdLocal }
    }
    Text { x: 62; y: 22; height: 16; text: "Use BSD local files (/etc) for authentication"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 60; y: 46; width: 322; height: 28
        text: "Enabling use for authentication will add the directory domain \n\"/BSD/local\" to the authentication search policy."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap
    }

    Rectangle { x: 20; y: 89.5; width: 455; height: 1; color: root.divColor }

    Text { x: 20; y: 99; width: 200; height: 16; text: "NIS Server Configuration"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 38; y: 131; width: 89; height: 16; text: "Domain name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 134; y: 126; width: 342; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: domainInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 38; y: 159; width: 89; height: 16; text: "Servers:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 135; y: 159; width: 340; height: 70
        color: root.boxBg; border.width: 1; border.color: root.boxBorder
        TextEdit { id: serversInput; anchors.fill: parent; anchors.margins: 5; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; wrapMode: TextEdit.Wrap; clip: true }
    }

    Text {
        x: 135; y: 237; width: 340; height: 42
        text: "Add NIS server name(s) or IP address(es) for better security.  You must use IP address(es) if DNS is not available on your network."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap
    }

    // NIS domain checkbox (20,295)
    Rectangle {
        x: 20; y: 295; width: 16; height: 16; radius: 4.5; color: root.ctrlBg
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useNisDomain = !root.useNisDomain }
    }
    Text { x: 42; y: 295; height: 16; text: "Use NIS domain for authentication"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 40; y: 319; width: 322; height: 28
        text: "Enabling use for authentication will add the directory domain \n\"/BSD/<domain name>\" to the authentication search policy."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 331; y: 355; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 409; y: 355; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
