import QtQuick
import Ambrosia

// Safari Quick Website Search Manage Websites sheet (SearchPreferences, 368x289).
// Pixel-matched against macOS 27.3 Safari.framework (SearchPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 368
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var websites: []
    property int selectedIndex: -1

    signal removeClicked(int selectedIndex)
    signal removeAllClicked()
    signal doneClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color emptyText: dark ? "#828282" : "#8c8c8c"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color headerDivider: dark ? "#444444" : "#e5e5e5"
    readonly property color headerBottom: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerSub: dark ? "#323232" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
            x: 1
            y: 29
            width: 326
            height: 0.5
            color: root.headerSub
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
                color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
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
