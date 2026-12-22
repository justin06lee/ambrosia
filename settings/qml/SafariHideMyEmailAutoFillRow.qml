// SafariHideMyEmailAutoFillRow.qml — macOS 27.3 Safari Hide My Email AutoFill completion row
// Nib: Safari.framework/HideMyEmailAutoFillCellView.nib (272x45)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 272
    implicitHeight: 45
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string aliasAddress: "random.alias@icloud.com"
    property string subtitle: "Created for this website \u2014 Hide My Email"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    Text {
        x: 0; y: 6; width: 272
        text: root.matchNib ? "hide my email address value (do not localize)" : root.aliasAddress
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryColor
        elide: Text.ElideRight
    }

    Text {
        x: 0; y: 23; width: 272
        text: root.subtitle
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
