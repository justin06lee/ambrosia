import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 ConfigurationProfilesUI.framework GetEnrollmentProfile.nib (645x585).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "Allow \u201C%@\u201D to manage your computer:"
    property string statusText: "<Do Not Localize>"

    signal cancelClicked()
    signal retryClicked()

    implicitWidth: 645
    implicitHeight: 585

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color boxBorder: dark ? "#9c9b9b" : "#808080"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 20; width: 605; height: 16
        text: root.headingText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    // Bordered enrollment web/profile content container (20, 44, 605x477 r=4)
    Rectangle {
        x: 20; y: 44; width: 605; height: 477; radius: 4
        color: "transparent"
        border.width: 1
        border.color: root.boxBorder
    }

    Rectangle {
        x: 21; y: 541; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Text {
        x: 95; y: 547; width: 465; height: 14
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.ink
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 568.5; y: 541; width: 56.5; height: 24; radius: 6
        color: retMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Retry"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: retMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.retryClicked() }
    }
}
