import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string notificationTitle: ""
    property string notificationSubtitle: ""
    property string notificationMessage: ""

    implicitWidth: 452
    implicitHeight: 127
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 8; y: 15; width: 54.5; height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Title:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 67.5; y: 9; width: 375.5; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.notificationTitle
                onTextEdited: root.notificationTitle = text
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }

    Text {
        x: 8; y: 40; width: 54.5; height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Subtitle:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 67.5; y: 37; width: 375.5; height: 21; radius: 6.5
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 5.5
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.notificationSubtitle
                onTextEdited: root.notificationSubtitle = text
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }

    Text {
        x: 8; y: 65; width: 54.5; height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Message:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 67.5; y: 62; width: 375.5; height: 56; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextEdit {
                anchors.fill: parent
                anchors.margins: 4
                text: root.notificationMessage
                onTextChanged: root.notificationMessage = text
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 11
                wrapMode: TextEdit.Wrap
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }
}
