import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: RemindersQuickLookExtension.appex TTRMQLRootViewController.nib (480x76).
// Quick Look summary card showing a reminder's centered title and notes preview.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: matchNib ? "Title - DO NOT LOCALIZE" : "Review Quarterly Plan"
    property string notesText: matchNib ? "Notes - DO NOT LOCALIZE" : "Finalize milestones before Friday"

    implicitWidth: 480
    implicitHeight: 76

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 18
        y: 20
        width: root.width - 36
        height: 16
        text: root.titleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 18
        y: 40
        width: root.width - 36
        height: 16
        text: root.notesText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
