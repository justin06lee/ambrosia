import QtQuick
import Ambrosia 1.0

// Notes Sharing Extension target note title selector row matched to macOS 27.3
// com.apple.Notes.SharingExtension.appex/ICSEMacNoteTitleView.nib (351x17).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string noteTitle: "New Note"

    signal activated()

    implicitWidth: 351
    implicitHeight: 17
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 0
        width: parent.width - 24
        height: parent.height
        text: root.matchNib ? "Do not localize" : root.noteTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.inkColor
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
