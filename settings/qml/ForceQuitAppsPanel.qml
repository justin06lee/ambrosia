import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headerText: "If an app doesn’t respond for a while, select its name and click Force Quit."
    property string footerText: "You can open this window by pressing Command-Option-Escape."

    signal forceQuitClicked()

    implicitWidth: 370
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 18; y: 20; width: 334; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<Do not localize>>" : root.headerText
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20; y: 44; width: 330; height: 174
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    Text {
        x: 18; y: 234; width: 238.5; height: 13
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<Do not localize>>" : root.footerText
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 10; renderType: Text.NativeRendering
    }

    Rectangle {
        x: 262.5; y: 234; width: 91.5; height: 28; radius: 14
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: "Force Quit"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.forceQuitClicked() }
    }
}
