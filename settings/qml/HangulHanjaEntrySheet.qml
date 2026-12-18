// macOS 26 Korean Input Method Hangul/Hanja dictionary entry sheet — pixel-matched to
// DictionaryMain-win-317x129 (KoreanIM.app) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 317
    implicitHeight: 129
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string hangul: ""
    property string hanja: ""

    signal cancelled()
    signal saved(string hangul, string hanja)

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 31
        y: 21
        width: 49
        height: 19
        text: "Hangul:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 85
        y: 19
        width: 213
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.hangul
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.hangul = text
        }
    }

    Text {
        x: 39.5
        y: 58
        width: 41
        height: 16
        text: "Hanja:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 85
        y: 53
        width: 213
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.hanja
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.hanja = text
        }
    }

    // Cancel button
    Rectangle {
        x: 145
        y: 85
        width: 70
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

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Save button
    Rectangle {
        x: 227
        y: 85
        width: 70
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.saved(root.hangul, root.hanja)
        }
    }
}
