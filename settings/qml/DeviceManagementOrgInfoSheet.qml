import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 ConfigurationProfilesUI.framework CloudConfigInfoSheetController.nib (500x133).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "<DNL> Org Info (New)"
    property string infoText: "<DNL> Info text"

    signal okClicked()

    implicitWidth: 500
    implicitHeight: 133

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 30; y: 20; width: 440; height: 16
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 12; y: 43.5; width: 476; height: 1
        color: root.ruleColor
    }

    Text {
        x: 32; y: 53; width: 436; height: 16
        text: root.infoText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 419; y: 89; width: 61; height: 24; radius: 6
        color: okMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
