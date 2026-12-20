import QtQuick
import Ambrosia

// System Choose Identity Certificate sheet, pixel-matched to macOS 27.3 Golden Gate
// SecurityInterface.framework ChooseIdentityPanel.nib (535×496 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 535
    implicitHeight: 496
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    signal helpClicked()
    signal toggleCertificateClicked()
    signal cancelClicked()
    signal chooseClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    // Identities table (16,92 503×102)
    Rectangle {
        x: 16; y: 92; width: 503; height: 102
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    Text {
        x: 17; y: 213; width: 140; height: 14
        text: "Certificate Information:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Certificate details view (17,230 501×197)
    Rectangle {
        x: 17; y: 230; width: 501; height: 197
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    // Footer buttons
    Rectangle {
        x: 18; y: 457; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        x: 106; y: 457; width: 119; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Hide Certificate"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleCertificateClicked() }
    }
    Rectangle {
        x: 366; y: 457; width: 70.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 448.5; y: 457; width: 70.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Choose"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.chooseClicked() }
    }
}
