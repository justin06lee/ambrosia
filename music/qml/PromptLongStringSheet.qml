import QtQuick
import Ambrosia

// Music Prompt For Long String sheet (360x158 pt, measured offscreen from
// macOS 27.3 Music.app PromptForLongString.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property string promptLabel: "Prompt:"
    property string textValue: ""

    signal accepted(string text)
    signal cancelled()

    implicitWidth: 360
    implicitHeight: 149
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 3.5; height: 16
            text: root.promptLabel
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Multiline text field (19, 21, 322x72, r=7)
        Rectangle {
            x: 19; y: 21
            width: 322; height: 72
            radius: 7
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim

            TextEdit {
                anchors.fill: parent
                anchors.margins: 6
                text: root.textValue
                onTextChanged: if (text !== root.textValue) root.textValue = text
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                wrapMode: TextEdit.Wrap
                renderType: TextEdit.NativeRendering
                clip: true
            }
        }

        Rectangle {
            x: 164; y: 105; width: 84; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 256; y: 105; width: 84; height: 24; radius: 7
            color: !root.activeControls
                ? (okMa.pressed ? root.btnPressed : root.btnBg)
                : (okMa.pressed ? root.accentPressed : root.accentBlue)
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.activeControls ? "#ffffff" : root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.textValue) }
        }
    }
}
