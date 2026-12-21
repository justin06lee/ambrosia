import QtQuick
import Ambrosia

// Directory Utility BSD Flat File & NIS Configuration sheet, pixel-matched to
// macOS 27.3 Directory Utility.app BSDComboPanel.nib (495×399 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 495
    implicitHeight: 399
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool useBsdLocal: false
    property alias domainName: domainInput.text
    property alias serversText: serversInput.text
    property bool useNisDomain: false

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkLabelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color divColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // BSD Local checkbox (40,22)
    Rectangle {
        x: 40; y: 22; width: 16; height: 16; radius: 4.5; color: root.ctrlBg
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useBsdLocal = !root.useBsdLocal }
    }
    Text { x: 62; y: 22; height: 16; text: "Use BSD local files (/etc) for authentication"; color: root.checkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
    Text {
        x: 60; y: 46; width: 380; height: 28
        text: "Enabling use for authentication will add the directory domain\n\"/BSD/local\" to the authentication search policy."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; renderType: Text.QtRendering
    }

    Rectangle { x: 12; y: 89.5; width: 471; height: 1; color: root.divColor }

    Text { x: 20; y: 99; width: 200; height: 16; text: "NIS Server Configuration"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }

    Text { x: 38; y: 131; width: 89; height: 16; text: "Domain name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
    Rectangle {
        x: 134; y: 126; width: 342; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: domainInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 38; y: 159; width: 89; height: 16; text: "Servers:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
    Rectangle {
        x: 135; y: 159; width: 340; height: 70
        color: root.boxBg; border.width: 1; border.color: root.boxBorder
        TextEdit { id: serversInput; anchors.fill: parent; anchors.margins: 5; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; wrapMode: TextEdit.Wrap; clip: true }
    }

    Text {
        x: 135; y: 237; width: 350; height: 42
        text: "Add NIS server name(s) or IP address(es) for better security.\nYou must use IP address(es) if DNS is not available on your\nnetwork."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; renderType: Text.QtRendering
    }

    // NIS domain checkbox (20,295)
    Rectangle {
        x: 20; y: 295; width: 16; height: 16; radius: 4.5; color: root.ctrlBg
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useNisDomain = !root.useNisDomain }
    }
    Text { x: 42; y: 295; height: 16; text: "Use NIS domain for authentication"; color: root.checkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
    Text {
        x: 40; y: 319; width: 380; height: 28
        text: "Enabling use for authentication will add the directory domain\n\"/BSD/<domain name>\" to the authentication search policy."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; renderType: Text.QtRendering
    }

    Rectangle {
        x: 331; y: 355; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 409; y: 355; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
