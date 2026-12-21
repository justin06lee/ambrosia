// ClipboardInfoViewerPane.qml — macOS 27.3 Golden Gate GLUT Clipboard informational text viewer panel
// Nib: GLUT.framework/GLUTClipboard-win-583x227 (583x227)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 583
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string heading: "Informational Text"
    property alias contentText: contentEdit.text

    color: isDark ? "#242222" : "#ffffff"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 3
        text: root.heading
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Rectangle {
        x: 0
        y: 19
        width: parent.width
        height: 188
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        Flickable {
            anchors.fill: parent
            anchors.margins: 4
            contentWidth: width
            contentHeight: contentEdit.paintedHeight
            clip: true

            TextEdit {
                id: contentEdit
                width: parent.width
                wrapMode: TextEdit.Wrap
                readOnly: true
                selectByMouse: true
                color: root.isDark ? "#fafafa" : "#1d1d1d"
                font.family: Theme.uiFont
                font.pixelSize: 12
            }
        }
    }
}
