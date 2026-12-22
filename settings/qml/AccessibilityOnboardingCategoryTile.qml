import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: UniversalAccess.framework
// UAOnboardingWelcomeCategoryViewController.nib (140x140).
// Accessibility onboarding category tile with 62pt centered glyph stage and bottom caption.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string categoryTitle: matchNib ? "Label" : "Vision"

    implicitWidth: 140
    implicitHeight: 140

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 8
        y: 93
        width: root.width - 16
        height: 41
        text: root.categoryTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignTop
        wrapMode: Text.WordWrap
    }
}
