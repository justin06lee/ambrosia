// CalendarItemBrowserSheet.qml — macOS 27.3 Automator Calendar Item Browser picker sheet
// Nib: Get Specified Calendar Items.action/iCalBrowser-win-408x226 (408x226)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 408
    implicitHeight: 226
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property var itemsModel: []
    property int selectedIndex: -1
    signal cancelClicked()
    signal addClicked(int index)

    readonly property color hdrInk: dark ? "#ffffff" : "#272727"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: dark ? "#383838" : "#e5e5e5"
    readonly property color subSep: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color colSep: dark ? "#424242" : "#e5e5e5"

    Rectangle {
        x: 20; y: 20; width: 368; height: 143
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1
        clip: true

        Rectangle { x: 26; y: 7; width: 1; height: 16; color: root.colSep }
        Text {
            x: 32; y: 7; height: 16
            text: "Name"
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
            color: root.hdrInk
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { x: 1; y: 28; width: 366; height: 1; color: root.hdrSep }
        Rectangle { x: 1; y: 29; width: 366; height: 0.5; color: root.subSep }

        Item {
            x: 1; y: 29; width: 366; height: 113
            clip: true
            Repeater {
                model: 7
                Rectangle {
                    x: 0
                    y: (index === 0) ? 0.5 : index * 19
                    width: 366
                    height: (index === 0) ? 18.5 : 19
                    color: (index % 2 === 1) ? root.wellAlt : root.wellFill
                }
            }
        }
    }

    Rectangle {
        x: 261.5; y: 183; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 339.5; y: 183; width: 48.5; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Add"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked(root.selectedIndex) }
    }
}
