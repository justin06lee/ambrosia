import QtQuick
import Ambrosia

// Safari Custom User Agent sheet (OtherUserAgentSheet, 370x163).
// Pixel-matched against macOS 27.3 Safari.framework (OtherUserAgentSheet.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 370
    implicitHeight: 163
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string userAgent: ""

    signal cancelled()
    signal accepted(string userAgent)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#414040" : "#eaeaea"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Text {
        x: 18
        y: 20
        width: 300
        text: "Type a custom user agent string for this page."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 20
        y: 44
        width: 330
        height: 55
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.Wrap
            text: root.userAgent
            onTextChanged: root.userAgent = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 206
        y: 119
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 284
        y: 119
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.userAgent) }
    }
}
