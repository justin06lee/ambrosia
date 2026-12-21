// QuartzExpressionEditorPane.qml — macOS 27.3 Quartz Composer Mathematical Expression editor pane
// Nib: QuartzComposer.framework/QCExpressionUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property alias expressionText: exprEdit.text
    property string statusText: ""

    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"

    Rectangle {
        x: 20; y: 20; width: 260; height: 47
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1

        Flickable {
            anchors.fill: parent; anchors.margins: 2
            clip: true
            contentWidth: width
            contentHeight: exprEdit.paintedHeight
            TextEdit {
                id: exprEdit
                width: parent.width
                font.family: Theme.uiFont; font.pixelSize: 12
                color: root.labelInk
                wrapMode: TextEdit.Wrap
            }
        }
    }

    Text {
        x: 37; y: 75; width: 246; height: 14
        visible: root.statusText.length > 0
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
}
