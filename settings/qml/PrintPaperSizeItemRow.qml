import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingUI.bundle/PMPaperSizeItem.nib (313x28).
Item {
    id: root
    implicitWidth: 313
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string paperName: "<paper name>"
    property string paperSize: "<paper size>"
    property bool selected: false
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 36; y: 6; width: 196; height: 16
        text: root.paperName
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 242.5; y: 9; width: 64; height: 12
        text: root.paperSize
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
