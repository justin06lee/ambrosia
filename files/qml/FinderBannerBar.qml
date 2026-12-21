import QtQuick
import Ambrosia

// Finder inline action banner strip, pixel-matched to macOS 27.3
// Finder.app BannerView.nib (256×20 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 256
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string message: "Text"
    property string secondaryLabel: "Second"
    property string primaryLabel: "Button"

    signal secondaryClicked()
    signal primaryClicked()

    readonly property color labelInk: dark ? "#dad9d9" : "#515151"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 10; y: 2.5; width: 108; height: 15
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 125; y: 0; width: 60; height: 20; radius: 5
        color: secMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: root.secondaryLabel; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { id: secMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.secondaryClicked() }
    }

    Rectangle {
        x: 193; y: 0; width: 55; height: 20; radius: 5
        color: priMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: root.primaryLabel; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { id: priMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.primaryClicked() }
    }
}
