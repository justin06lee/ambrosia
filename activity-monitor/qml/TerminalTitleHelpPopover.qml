import QtQuick
import Ambrosia

// Terminal Custom Window & Tab Title Escape Sequence help popover,
// pixel-matched to macOS 27.3 Terminal.app TTAppPreferences.nib (434×317 pt).
Item {
    id: root

    property bool dark: Theme.dark

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"

    implicitWidth: 434
    implicitHeight: 317

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Text {
        x: 18; y: 20; width: 398
        text: "Programs may set custom window and tab titles by sending commands to Terminal. You may configure your shell or other programs to use this to display informational text. You may also set them manually using the Inspector."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 18; y: 104; width: 398
        text: "Window and tab titles may be set using the Operating System Command (OSC) escape sequence:\n\n\tESC ] Ps ; Pt BEL\n\nThe parameter Ps is either 1 (tab title\u2014aka \u201cicon title\u201d) or 2 (window title) and Pt is the title text.\n\nA custom window title will be displayed within the tab title (along with the other selected items) if there is no custom tab title.\n\nThe following example shell command sets the tab title to \u201cMy Tab\u201d:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Text {
        x: 18; y: 286; width: 398; height: 12
        text: "\tprintf '\\e]1;%s\\a' 'My Tab'"
        color: root.ink
        font.family: Theme.monoFont
        font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 10 })
    }
}
