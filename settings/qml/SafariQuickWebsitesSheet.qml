import QtQuick
import Ambrosia

// Safari Quick Website Search Manage Websites sheet (SearchPreferences, 368x289).
// Pixel-matched against macOS 26 Safari.framework (SearchPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 368
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var websites: []
    property int selectedIndex: -1

    signal removeClicked(int selectedIndex)
    signal removeAllClicked()
    signal doneClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color emptyText: dark ? "#808080" : "#8c8c8c"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerDivider: dark ? "#424242" : "#e5e5e5"
    readonly property color headerBottom: dark ? "#383838" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        x: 20
        y: 20
        width: 328
        height: 206
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1
            y: 1
            width: 326
            height: 27

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "Website"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.labelText
            }
            Rectangle {
                x: 296
                y: 6
                width: 1
                height: 16
                color: root.headerDivider
            }
        }
        Rectangle {
            x: 1
            y: 28
            width: 326
            height: 1
            color: root.headerBottom
        }
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: 326
            height: 0.5
            color: "#2e2e2e"
        }

        ListView {
            x: 1
            y: 29
            width: 326
            height: 176
            clip: true
            model: root.websites
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: root.selectedIndex === index ? Theme.accent : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedIndex === index ? "#ffffff" : root.labelText
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    Text {
        visible: root.websites.length === 0
        x: 38
        y: 113.5
        width: 292
        horizontalAlignment: Text.AlignHCenter
        text: "No Websites"
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.emptyText
    }

    Rectangle {
        x: 20
        y: 246
        width: 91
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.removeClicked(root.selectedIndex) }
    }

    Rectangle {
        x: 123
        y: 246
        width: 91
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Remove All"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.removeAllClicked() }
    }

    Rectangle {
        x: 292
        y: 246
        width: 56
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
