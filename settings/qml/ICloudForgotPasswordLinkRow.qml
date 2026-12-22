// ICloudForgotPasswordLinkRow.qml — macOS 27.3 iCloud Forgot Password link slice
// Nib: iCloudSwiftUIPlugin.bundle/iCloudAccountForgotPasswordSlice.nib (428x14)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 428
    implicitHeight: 14
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string linkText: matchNib ? "Forgot Apple Account or password?" : "Forgot account or password?"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#303030"

    color: bgColor

    Text {
        x: 216; y: 0; width: 196
        text: root.linkText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
