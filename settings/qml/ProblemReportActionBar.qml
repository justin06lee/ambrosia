import QtQuick
import Ambrosia

// Problem Reporter action footer bar (ProblemReportWindow action strip, 496x55).
// Pixel-matched against macOS 26 Problem Reporter.app (ProblemReportWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 496
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool detailsShown: false

    signal toggleDetailsClicked()
    signal dontSendClicked()
    signal sendClicked()

    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        x: 1
        y: 11
        width: 109.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.detailsShown ? "Hide Details" : "Show Details"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.detailsShown = !root.detailsShown;
                root.toggleDetailsClicked();
            }
        }
    }

    Rectangle {
        x: 264
        y: 11
        width: 109.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Don't Send"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.dontSendClicked() }
    }

    Rectangle {
        x: 385.5
        y: 11
        width: 109.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Send to Apple"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.sendClicked() }
    }
}
