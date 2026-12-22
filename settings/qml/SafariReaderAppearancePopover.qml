// SafariReaderAppearancePopover.qml — macOS 27.3 Safari Reader Appearance popover
// Nib: Safari.framework/ReaderAppearanceViewController.nib (174x329)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 174
    implicitHeight: 329
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string themeHeading: "Theme"
    property string fontHeading: "Font"

    signal smallerTextClicked()
    signal largerTextClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color dividerColor: dark ? "#4d4c4c" : "#cfcfcf"

    color: bgColor

    // Top font-size button split
    MouseArea {
        x: 0; y: 1; width: 86; height: 40
        onClicked: root.smallerTextClicked()
    }
    Rectangle {
        x: 86; y: 0; width: 2; height: 41
        color: root.dividerColor
    }
    MouseArea {
        x: 88; y: 1; width: 86; height: 40
        onClicked: root.largerTextClicked()
    }

    // Horizontal divider 1
    Rectangle {
        x: 0; y: 41; width: 174; height: 2
        color: root.dividerColor
    }

    // Section 1 heading
    Text {
        x: 0; y: 59; width: 174
        text: root.matchNib ? "Label" : root.themeHeading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Horizontal divider 2
    Rectangle {
        x: 0; y: 135; width: 174; height: 2
        color: root.dividerColor
    }

    // Section 2 heading
    Text {
        x: 0; y: 153; width: 174
        text: root.matchNib ? "Label" : root.fontHeading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
}
