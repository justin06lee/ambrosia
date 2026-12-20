import QtQuick
import Ambrosia

// Third-Party Printer Modules Info sheet (PrintingPrivateModulesInfo, 384x401).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (PrintingPrivateModulesInfo.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 384
    implicitHeight: 401
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var modules: []

    signal helpClicked()
    signal doneClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#414040" : "#eaeaea"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 18; y: 20; width: 348
        wrapMode: Text.WordWrap
        text: "The following third party printer modules are running\nto discover printers."
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 18; y: 69; width: 348
        wrapMode: Text.WordWrap
        text: "Third-party drivers and software may not be necessary\nto use this printer."
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Text {
        x: 22; y: 118; width: 340
        wrapMode: Text.WordWrap
        text: "Select AirPrint when setting up a printer to allow your\nMac to seamlessly print without third-party software. If\nyou aren’t sure if your printer supports AirPrint, check\nwith the manufacturer."
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 20; y: 197; width: 344; height: 140
        color: root.boxFill
        border.width: 1; border.color: root.boxBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.modules
            delegate: Item {
                required property var modelData
                width: ListView.view.width
                height: 22
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
                }
            }
        }
    }

    Rectangle {
        x: 20; y: 357; width: 24; height: 24; radius: 12; color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 264; y: 357; width: 100; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
