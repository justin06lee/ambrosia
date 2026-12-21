// QuartzStringFormatPane.qml — Quartz Composer String Format inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCStringFormatUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string formatString: ""

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color fieldBg: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#474646" : "#dbdbdb"
    readonly property color labelBold: dark ? "#e5e5e5" : "#262626"
    readonly property color dimNoteText: "#505050"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 28; y: 6
        text: "Format String"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 185; radius: 10
        color: root.cardBg

        // Multiline format string field (abs 36, 37, 224x91 -> rel 19, 19)
        Rectangle {
            x: 19; y: 19; width: 224; height: 91; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextEdit {
                anchors.fill: parent
                anchors.margins: 5
                text: root.formatString
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelBold
                onTextChanged: root.formatString = text
            }
        }

        Text {
            x: 19; y: 125; width: 228
            text: "Use the special character sequence \"%@\" to specify the arguments.  To add line breaks press Option+Return."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.dimNoteText
        }
    }
}
