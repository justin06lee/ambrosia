import QtQuick
import Ambrosia

// Setup Assistant 6-digit device migration pairing code pane (macOS 27.3 Pairing View, 499x401).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string codeLeft: "123"
    property string codeRight: "456"
    property string statusText: "Verify that this code matches the code on your other computer."

    implicitWidth: 499
    implicitHeight: 401
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: -12
        y: 40
        width: 71
        height: 30
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: root.codeLeft
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 30
        font.weight: Font.Light
    }

    Text {
        x: 71
        y: 40
        width: 73
        height: 30
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        text: root.codeRight
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 30
        font.weight: Font.Light
    }

    Text {
        x: 0
        y: 215
        width: 480
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Label" : root.statusText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
