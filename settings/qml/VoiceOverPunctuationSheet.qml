import QtQuick
import Ambrosia

// VoiceOver Verbosity Punctuation custom groups & rules sheet, pixel-matched to macOS 26
// VoiceOver Utility Verbosity-PunctuationSheet.nib (698×385 pt).
Rectangle {
    id: root

    implicitWidth: 698
    implicitHeight: 385
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal addGroupClicked()
    signal removeGroupClicked()
    signal addRuleClicked()
    signal removeRuleClicked()
    signal doneClicked()

    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color segDiv: Theme.dark ? "#646464" : "#adadad"

    // Left punctuation groups list (20,20 150×269)
    Rectangle {
        x: 20; y: 20; width: 150; height: 269
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
    }

    // Left +|- segmented control (21,297 48×24)
    Rectangle {
        x: 21; y: 297; width: 48; height: 24; radius: 6; color: root.ctrlFill
        Rectangle { x: 23.5; y: 5; width: 1; height: 14; color: root.segDiv }
        Rectangle { x: 11.5; y: 7; width: 1.5; height: 10; radius: 0.75; color: root.ctrlInk }
        Rectangle { x: 7.25; y: 11.25; width: 10; height: 1.5; radius: 0.75; color: root.ctrlInk }
        Rectangle { x: 31; y: 11.25; width: 10; height: 1.5; radius: 0.75; color: root.ctrlInk }
        MouseArea { x: 0; y: 0; width: 24; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.addGroupClicked() }
        MouseArea { x: 24; y: 0; width: 24; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.removeGroupClicked() }
    }

    // Right punctuation substitution rules table (178,20 500×269)
    Rectangle {
        x: 178; y: 20; width: 500; height: 269
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
    }

    // Right +|- segmented control (179,297 48×24)
    Rectangle {
        x: 179; y: 297; width: 48; height: 24; radius: 6; color: root.ctrlFill
        Rectangle { x: 23.5; y: 5; width: 1; height: 14; color: root.segDiv }
        Rectangle { x: 11.5; y: 7; width: 1.5; height: 10; radius: 0.75; color: root.ctrlInk }
        Rectangle { x: 7.25; y: 11.25; width: 10; height: 1.5; radius: 0.75; color: root.ctrlInk }
        Rectangle { x: 31; y: 11.25; width: 10; height: 1.5; radius: 0.75; color: root.ctrlInk }
        MouseArea { x: 0; y: 0; width: 24; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.addRuleClicked() }
        MouseArea { x: 24; y: 0; width: 24; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.removeRuleClicked() }
    }

    Rectangle {
        x: 622; y: 341; width: 56; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Done"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
