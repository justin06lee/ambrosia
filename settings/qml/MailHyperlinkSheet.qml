import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 365
    implicitHeight: 152
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string urlText: ""

    signal removeLinkRequested()
    signal cancelled()
    signal accepted(string url)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20
        text: "Enter the Internet address (URL) for this link."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 19
        y: 43
        width: 327
        height: 47
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.Wrap
            text: root.urlText
            onTextChanged: root.urlText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
            clip: true
            font.letterSpacing: Theme.trackingFor(13)
        }
    }

    Rectangle {
        x: 20
        y: 108
        width: 101
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Remove Link"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(13)
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeLinkRequested()
        }
    }

    Rectangle {
        x: 189
        y: 108
        width: 72
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(13)
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 273
        y: 108
        width: 72
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(13)
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.urlText)
        }
    }
}
