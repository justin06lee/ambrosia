import QtQuick
import Ambrosia

// Voice Control / Dictation command disambiguation window (macOS 27.3 SODisambiguationWindow, 528x513).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string promptText: root.matchNib ? "<DO NOT LOCALIZE>" : "Choose a command:"

    signal cancelled()

    implicitWidth: 528
    implicitHeight: 513
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color wellBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        text: root.promptText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 20
        y: 44
        width: 488
        height: 410
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder
    }

    Rectangle {
        x: 442
        y: 469
        width: 66
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
