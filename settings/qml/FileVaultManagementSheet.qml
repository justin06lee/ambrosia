import QtQuick
import Ambrosia

// FileVault Disk Encryption Management sheet (Setup Assistant FDEManagement, 561x422).
// Pixel-matched against macOS 27.3 Setup Assistant.app (FDEManagement.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 561
    implicitHeight: 422
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: ""
    property var users: []
    property int selectedIndex: -1
    property bool canContinue: false

    signal cancelled()
    signal continueClicked(int selectedIndex)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#222222"
    readonly property color disBtnFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color disBtnText: dark ? "#6d6d6d" : "#c3c3c3"

    Text {
        x: 18
        y: 20
        width: 525
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20
        y: 44
        width: 521
        height: 314
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.users
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 24
                color: root.selectedIndex === index ? Theme.accent : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedIndex === index ? "#ffffff" : root.labelText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    Rectangle {
        x: 384.5
        y: 378
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 462.5
        y: 378
        width: 78.5
        height: 24
        radius: 6
        color: root.canContinue ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canContinue ? root.btnText : root.disBtnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canContinue
            onClicked: root.continueClicked(root.selectedIndex)
        }
    }
}
