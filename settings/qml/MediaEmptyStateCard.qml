import QtQuick
import Ambrosia

// Media library empty-state lockup card (macOS 27.3 AMPEmptyStateLockup, 440x227).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: root.matchNib ? "Multiline Label" : "No Items"
    property string bodyText: root.matchNib ? "Multiline Label" : "Items you add will appear here."
    property string actionText: root.matchNib ? "Button" : "Browse"

    signal actionClicked()

    implicitWidth: 440
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 80x80 icon slot (empty in nib default)
    Item {
        x: 180
        y: 20
        width: 80
        height: 80
    }

    Text {
        x: 20
        y: 112
        width: 400
        horizontalAlignment: Text.AlignHCenter
        text: root.headingText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 26
    }

    Text {
        x: 20
        y: 155
        width: 400
        horizontalAlignment: Text.AlignHCenter
        text: root.bodyText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 188
        y: 183
        width: 64.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: root.actionText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.actionClicked()
        }
    }
}
