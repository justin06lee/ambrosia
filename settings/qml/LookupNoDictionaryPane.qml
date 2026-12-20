// macOS 27.3 Golden Gate Look Up No Local Dictionary Available pane — pixel-matched to
// LookupViewService_LookupViewService_NoDictionary-view-390x373 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 390
    implicitHeight: 373
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark

    signal configureDictionariesClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headingColor: dark ? "#b4b4b4" : "#555555"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#474646" : "#e2e2e2"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 138.5
        width: 350
        height: 16
        text: "No Local Dictionary Available"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.headingColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Configure Dictionaries button (115.5,174.5 159x24, r: 6)
    Rectangle {
        x: 115.5
        y: 174.5
        width: 159
        height: 24
        radius: 6
        color: noDictCfgMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Configure Dictionaries"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: noDictCfgMa
            anchors.fill: parent
            onClicked: root.configureDictionariesClicked()
        }
    }
}
