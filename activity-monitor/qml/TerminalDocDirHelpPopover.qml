import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Working Directory & Document Escape Sequence Help Popover
// (TTAppPreferences.nib, 456x262).
Item {
    id: root
    implicitWidth: 456
    implicitHeight: 262

    property bool dark: Theme.dark

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 20; width: 416; height: 48
        text: "Programs notify Terminal of the current working directory and document by sending it commands. You may need to configure your shell or other programs to enable this behavior."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 20; y: 88; width: 416; height: 28
        text: "The working directory and location of the current document may be set using the Operating System Command (OSC) escape sequence:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Text {
        x: 48; y: 130; width: 388; height: 14
        text: "ESC ] Ps ; Pt BEL"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Text {
        x: 20; y: 158; width: 416; height: 84
        text: "The parameter Ps is either 6 (document) or 7 (working directory) and Pt is a “file:” URL. The URL should include a hostname to disambiguate local and remote paths, and characters must be percent-encoded as appropriate.\n\nWhen both the working directory and document are set only the document is displayed."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
}
