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
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 12
            text: root.promptLabel
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Multiline text field (19, 30, 322x72, r=6)
        Rectangle {
            x: 19; y: 30
            width: 322; height: 72
            radius: 6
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
                wrapMode: TextEdit.Wrap
                renderType: Text.NativeRendering
                clip: true
            }
        }

        Rectangle {
            x: 164; y: 114; width: 84; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 256; y: 114; width: 84; height: 24; radius: 6
            color: !root.activeControls
                ? (okMa.pressed ? root.btnPressed : root.btnBg)
                : (okMa.pressed ? root.accentPressed : root.accentBlue)
            Text { anchors.centerIn: parent; text: "OK"; color: root.activeControls ? "#ffffff" : root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.textValue) }
        }
    }
}
