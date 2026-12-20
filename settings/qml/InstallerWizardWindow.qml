import QtQuick
import Ambrosia

// Installer.app main wizard window (PageUI, 620x416).
// Pixel-matched against macOS 27.3 Golden Gate Installer.app (PageUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 620
    implicitHeight: 416
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string stepTitle: ""
    property string backText: "Go Back"
    property string continueText: "Continue"
    property bool backEnabled: true
    property bool continueEnabled: true
    default property alias pageContent: contentArea.data

    signal goBack()
    signal goContinue()

    readonly property color fieldBg: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color boxBorder: dark ? "#403f3f" : "#ebebeb"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color labelText: dark ? "#e5e5e5" : "#242424"

    // Top step header text field (181, 10, 420x26)
    Rectangle {
        x: 181
        y: 10
        width: 420
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.stepTitle
            onTextEdited: root.stepTitle = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Bordered page content container (182, 36, 418x329.5)
    Rectangle {
        id: contentArea
        x: 182
        y: 36
        width: 418
        height: 329.5
        color: root.color
        border.width: 1
        border.color: root.boxBorder
    }

    // Go Back button (438.5, 378, 75x24)
    Rectangle {
        x: 438.5
        y: 378
        width: 75
        height: 24
        radius: 6
        color: root.btnFill
        opacity: root.backEnabled ? 1.0 : 0.45

        Text {
            anchors.centerIn: parent
            text: root.backText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.backEnabled
            onClicked: root.goBack()
        }
    }

    // Continue button (521.5, 378, 78.5x24)
    Rectangle {
        x: 521.5
        y: 378
        width: 78.5
        height: 24
        radius: 6
        color: root.btnFill
        opacity: root.continueEnabled ? 1.0 : 0.45

        Text {
            anchors.centerIn: parent
            text: root.continueText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.continueEnabled
            onClicked: root.goContinue()
        }
    }
}
