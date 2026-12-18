import QtQuick
import Ambrosia

// Safari Saved AutoFill Data sheet (AutoFillPreferences-win-368x289, 368x289pt).
// Measured against macOS 26 Safari AutoFillPreferences in Dark and Light modes.
Item {
    id: root
    implicitWidth: 368
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var websites: []
    property int selectedIndex: -1

    signal removeSelected(int index)
    signal removeAll()
    signal done()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerDivider: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSubDivider: dark ? "#2e2e2e" : "#ffffff"
    readonly property color colDivider: dark ? "#424242" : "#e5e5e5"
    readonly property color headerText: dark ? "#ffffff" : "#272727"
    readonly property color emptyText: dark ? "#808080" : "#8c8c8c"
    readonly property color rowText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPress: dark ? "#3b3b3b" : "#d6d6d6"
    readonly property color btnText: dark ? "#e8e8e8" : "#1d1d1d"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered table well with header bar
    Rectangle {
        x: 20
        y: 20
        width: 328
        height: 206
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Text {
            x: 11
            y: 8
            height: 15
            verticalAlignment: Text.AlignVCenter
            text: "Website"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerText
        }

        // Column resize divider
        Rectangle {
            x: 297
            y: 7.5
            width: 1
            height: 15
            color: root.colDivider
        }

        // Header bottom rule
        Rectangle {
            x: 1
            y: 28
            width: 326
            height: 1
            color: root.headerDivider
        }
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: 326
            height: 0.5
            color: root.headerSubDivider
        }

        Text {
            visible: root.websites.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 93.5
            height: 19
            verticalAlignment: Text.AlignVCenter
            text: "No Saved AutoFill Data"
            font.family: Theme.uiFont
            font.pixelSize: 15
            color: root.emptyText
        }

        ListView {
            visible: root.websites.length > 0
            x: 1
            y: 30
            width: 326
            height: 175
            clip: true
            model: root.websites
            delegate: Rectangle {
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex ? Theme.accent : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.rowText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    component AutoFillBtn: Rectangle {
        id: ab
        property string label: ""
        signal clicked()

        height: 24
        radius: 6
        color: abMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: ab.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: abMa
            anchors.fill: parent
            onClicked: ab.clicked()
        }
    }

    AutoFillBtn {
        x: 20
        y: 246
        width: 91
        label: "Remove"
        onClicked: root.removeSelected(root.selectedIndex)
    }

    AutoFillBtn {
        x: 123
        y: 246
        width: 91
        label: "Remove All"
        onClicked: root.removeAll()
    }

    AutoFillBtn {
        x: 292
        y: 246
        width: 56
        label: "Done"
        onClicked: root.done()
    }
}
