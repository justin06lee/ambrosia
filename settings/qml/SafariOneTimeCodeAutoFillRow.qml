// SafariOneTimeCodeAutoFillRow.qml — macOS 27.3 Safari One-Time Code AutoFill completion row
// Nib: Safari.framework/OneTimeCodeAutoFillCellView.nib (352x48)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 352
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string senderName: "From Messages"
    property string codeString: "123 456"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    Text {
        x: 40; y: 7; width: 306
        text: root.matchNib ? "Sender name (do not localize)" : root.senderName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryColor
        elide: Text.ElideRight
    }

    Text {
        x: 40; y: 24; width: 306
        text: root.matchNib ? "Code string (do not localize)" : root.codeString
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryColor
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
