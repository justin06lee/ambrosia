// DuplicateItemChooseSheet.qml — macOS 26 Installer locator duplicate item chooser sheet
// Nib: Install.framework/LocatorChoosePanel-win-430x389 (430x389)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 430
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property var items: []
    property int selectedIndex: -1
    signal chosen(int index)

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 21
        width: 390
        text: "Multiple copies of the following item were found.\nSelect the one you want to update:"
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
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
        border.color: root.isDark ? "#353535" : "#e5e5e5"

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
                color: index === root.selectedIndex ? "#007aff" : "transparent"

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
        width: 70
        height: 24
        radius: 6
        readonly property bool canChoose: root.selectedIndex >= 0 && root.selectedIndex < root.items.length
        color: canChoose
               ? (chooseArea.pressed ? "#0062cc" : "#007aff")
               : (root.isDark ? "#262626" : "#ececec")

        Text {
            anchors.centerIn: parent
            text: "Choose"
            color: chooseBtn.canChoose
                   ? "#ffffff"
                   : (root.isDark ? "#5c5c5c" : "#afafaf")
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
