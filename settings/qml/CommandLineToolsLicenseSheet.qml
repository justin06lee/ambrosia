import QtQuick
import Ambrosia

// Command Line Tools License Agreement sheet (LicensePanel, 640x480).
// Pixel-matched against macOS 27.3 Golden Gate Install Command Line Developer Tools.app (LicensePanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 640
    implicitHeight: 480
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string titleText: "Command Line Tools License Agreement"
    property string licenseText: ""

    signal disagreed()
    signal agreed()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 23
        y: 20
        width: 596
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelText
    }

    Rectangle {
        x: 20
        y: 44
        width: 600
        height: 373
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Flickable {
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            contentHeight: licLabel.implicitHeight
            Text {
                id: licLabel
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.licenseText
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: root.labelText
            }
        }
    }

    Rectangle {
        x: 440
        y: 437
        width: 84
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Disagree"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.disagreed() }
    }

    Rectangle {
        x: 536
        y: 437
        width: 84
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Agree"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.agreed() }
    }
}
