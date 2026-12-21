import QtQuick
import Ambrosia

// Wireless Diagnostics summary/notes detail viewer sheet (WDWelcome, 584x392).
// Pixel-matched against macOS 27.3 Golden Gate Wireless Diagnostics.app (WDWelcome.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 584
    implicitHeight: 392
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string detailsText: ""

    signal closed()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        x: 20
        y: 20
        width: 544
        height: 308
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Flickable {
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            contentHeight: detailLabel.implicitHeight
            Text {
                id: detailLabel
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.detailsText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
            }
        }
    }

    Rectangle {
        x: 480
        y: 348
        width: 84
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Close"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.closed() }
    }
}
