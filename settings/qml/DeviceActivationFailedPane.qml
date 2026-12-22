import QtQuick
import Ambrosia

// Device activation failed error pane (macOS 27.3 DeviceActivationFailedViewController, 540x272).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Activation Failed"
    property string summaryText: root.matchNib ? "Multiline Label" : "Unable to activate this device."
    property string detailText: root.matchNib ? "Multiline Label" : "Check your network connection and try again."

    implicitWidth: 540
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 92.5
        width: 500
        horizontalAlignment: Text.AlignHCenter
        text: root.titleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 24
    }

    Text {
        x: 20
        y: 132.5
        width: 500
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.summaryText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 16
    }

    Text {
        x: 20
        y: 163.5
        width: 500
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.detailText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
