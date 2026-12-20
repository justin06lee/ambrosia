import QtQuick
import Ambrosia
import Mail

// Mail Rule Reply Message sheet (416x249 pt, measured offscreen from
// macOS 27.3 Mail.app RulesPreferences.nib).
Item {
    id: root

    property bool dark: false
    property string replyText: ""

    signal accepted(string replyText)
    signal cancelled()

    implicitWidth: 416
    implicitHeight: 249

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#303030"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxRim: dark ? "#414040" : "#eaeaea"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#464544" : "#d8d8d8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 19; y: 20
            text: "Text to include before original message:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Reply message scroll text area (20, 44, 376x141)
        Rectangle {
            x: 20; y: 44
            width: 376; height: 141
            color: root.boxBg
            border.width: 1
            border.color: root.boxRim

            TextEdit {
                anchors.fill: parent
                anchors.margins: 6
                text: root.replyText
                onTextChanged: if (text !== root.replyText) root.replyText = text
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                wrapMode: TextEdit.Wrap
                renderType: Text.NativeRendering
                clip: true
            }
        }

        // Cancel button (248, 205, 66x24, r=6)
        Rectangle {
            x: 248; y: 205
            width: 66; height: 24
            radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: root.cancelled()
            }
        }

        // OK button (326, 205, 70x24, r=6)
        Rectangle {
            x: 326; y: 205
            width: 70; height: 24
            radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "OK"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                onClicked: root.accepted(root.replyText)
            }
        }
    }
}
