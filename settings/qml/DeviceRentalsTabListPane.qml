import QtQuick
import Ambrosia

// Device Rented Movies transfer tab pane (macOS 27.3 DeviceSettingsRentalsTabContent, 700x478).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"

    implicitWidth: 700
    implicitHeight: 478
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color wellBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color headerTopLine: root.dark ? "#222222" : "#fbfbfb"
    readonly property color headerRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color colDiv: root.dark ? "#424242" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component RentalsTable: Item {
        property string headerTitle: ""
        height: 440

        Rectangle {
            anchors.fill: parent
            color: root.wellBg
            border.width: 1
            border.color: root.wellBorder
        }

        Rectangle {
            x: 0
            y: 0
            width: parent.width - 1
            height: 29
            color: root.wellBg

            Rectangle {
                x: 0
                y: 0
                width: parent.width
                height: 1
                color: root.headerTopLine
            }

            Rectangle {
                x: 0
                y: 28
                width: parent.width
                height: 1
                color: root.headerRule
            }

            Text {
                x: 20
                y: 7
                text: parent.parent.headerTitle
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Rectangle {
                x: parent.width - 1
                y: 7
                width: 1
                height: 15
                color: root.colDiv
            }
        }
    }

    RentalsTable {
        x: 20
        y: 0
        width: 325
        headerTitle: "Rented Movies"
    }

    RentalsTable {
        x: 355
        y: 0
        width: 325
        headerTitle: "On \u201c" + root.deviceName + "\u201d"
    }

    Text {
        x: 18
        y: 444
        width: 664
        horizontalAlignment: Text.AlignHCenter
        text: "You must be connected to the internet to transfer a rented movie."
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }
}
