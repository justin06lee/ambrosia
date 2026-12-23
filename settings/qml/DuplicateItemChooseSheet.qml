// DuplicateItemChooseSheet.qml — macOS 27.3 Installer locator duplicate item chooser sheet
// Nib: Install.bundle/LocatorChoosePanel-win-430x389 (430x389)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 430
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var items: []
    property int selectedIndex: -1
    signal chosen(int index)

    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 20
        width: 390
        text: "Multiple copies of the following item were found.\nSelect the one you want to update:"
        color: root.dark ? "#ffffff" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    Rectangle {
        id: listFrame
        x: 20
        y: 60
        width: 390
        height: 266
        color: "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.items
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 8
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : "#1d1d1d"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                    onDoubleClicked: {
                        root.selectedIndex = index
                        root.chosen(index)
                    }
                }
            }
        }
    }

    Rectangle {
        id: chooseBtn
        x: 340.5
        y: 346
        width: 70.5
        height: 24
        radius: 6
        readonly property bool canChoose: root.selectedIndex >= 0 && root.selectedIndex < root.items.length
        color: canChoose
               ? (chooseArea.pressed ? "#0062cc" : Theme.accent.bg)
               : (root.dark ? "#2d2b2b" : "#f5f5f5")

        Text {
            anchors.centerIn: parent
            text: "Choose"
            color: chooseBtn.canChoose
                   ? "#ffffff"
                   : (root.dark ? "#616060" : "#b6b6b6")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            id: chooseArea
            anchors.fill: parent
            enabled: chooseBtn.canChoose
            onClicked: root.chosen(root.selectedIndex)
        }
    }
}
