import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 468
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string appTitle: "Freeform"
    property string noteText: ""
    property string destinationLabel: matchNib ? "DO NOT LOCALIZE" : "Board"
    property string selectedBoard: matchNib ? "" : "New Board"

    signal cancelClicked()
    signal saveClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color secondaryText: dark ? "#dad9d9" : "#515151"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header bar (y=0..39)
    Text {
        x: 202.5
        y: 11.5
        width: 63.5
        height: 16
        text: root.appTitle
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    // Top separator (y=39, h=1)
    Rectangle {
        x: 0
        y: 39
        width: parent.width
        height: 1
        color: root.ruleColor
    }

    // Content preview / note stage (16, 57, 436, 180)
    TextEdit {
        x: 16
        y: 57
        width: 436
        height: 180
        text: root.noteText
        wrapMode: TextEdit.Wrap
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        clip: true
        onTextChanged: root.noteText = text
    }

    // Bottom separator (y=253, h=1)
    Rectangle {
        x: 0
        y: 253
        width: parent.width
        height: 1
        color: root.ruleColor
    }

    // Board destination row (y=255..294)
    Text {
        x: 18
        y: 266.5
        width: 123.5
        height: 16
        text: root.destinationLabel
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    Text {
        visible: root.selectedBoard.length > 0
        x: 147.5
        y: 266.5
        width: 304.5
        height: 16
        text: root.selectedBoard
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryText
    }

    // Footer buttons (y=301.5, h=24)
    Rectangle {
        x: 312
        y: 301.5
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 384
        y: 301.5
        width: 66
        height: 24
        radius: 6
        color: saveMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: saveMa
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }
}
