import QtQuick
import Ambrosia

// Problem Reporter crash/configuration details pane (ProblemReportWindow details view, 496x413).
// Pixel-matched against macOS 27.3 Problem Reporter.app (ProblemReportWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 496
    implicitHeight: 413
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string reportText: ""

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3939" : "#e5e5e5"

    Text {
        x: 0
        y: 0
        width: 260
        text: "Problem Details and System Configuration"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 0
        y: 19
        width: 496
        height: 394
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Flickable {
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            contentHeight: bodyText.implicitHeight
            Text {
                id: bodyText
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.reportText
                font.family: Theme.monoFont
                font.pixelSize: 11
                color: root.labelText
            }
        }
    }
}
