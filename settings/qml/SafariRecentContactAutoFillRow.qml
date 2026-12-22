// SafariRecentContactAutoFillRow.qml — macOS 27.3 Safari Recently Used Contact AutoFill row
// Nib: Safari.framework/AddressBookRecentlyUsedAutoFillCellView.nib (347x42)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 347
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string contactName: "Alex Appleseed"
    property string fillSummary: "Home Address, Phone, Email"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    Text {
        x: 8; y: 5; width: 332
        text: root.matchNib ? "Contact Name - Label (do not localize)" : root.contactName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryColor
        elide: Text.ElideRight
    }

    Text {
        x: 8; y: 23; width: 332
        text: root.matchNib ? "Fill Information (do not localize)" : root.fillSummary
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
