import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 SharingPrefsExtension.appex HSConfirmationController.nib (466x160).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "Home Sharing is now on."
    property string bodyText: "Use the same Apple\u00A0Account \u201C%S\u201D when turning on Home Sharing for your other\ncomputers and devices."
    property string noteText: "Home Sharing is for personal use."

    signal okClicked()

    implicitWidth: 466
    implicitHeight: 160

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textInk: dark ? "#d2d2d2" : "#404040"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 20; width: 426; height: 17
        text: root.headingText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.textInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 45; width: 426
        text: root.bodyText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.textInk
        wrapMode: Text.WordWrap
        lineHeight: 14; lineHeightMode: Text.FixedHeight
    }

    Text {
        x: 20; y: 81; width: 426; height: 14
        text: root.noteText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.textInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 367.5; y: 116; width: 78; height: 24; radius: 6
        color: okMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
