import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 405
    implicitHeight: 190
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property bool askToSave: false
    property var excludedApps: []
    property int selectedIndex: -1
    signal askToSaveToggled(bool value)
    signal addRequested()
    signal removeRequested(int index)
    signal addCurrentRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Top checkbox: Ask to save changes
    Item {
        x: 10
        y: 11
        width: 160
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.askToSave
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Ask to save changes"
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.askToSave = !root.askToSave
                root.askToSaveToggled(root.askToSave)
            }
        }
    }

    Text {
        x: 27
        y: 31
        text: "Do not quit:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    // Zebra-striped table box
    Rectangle {
        id: tableBox
        x: 95.5
        y: 32
        width: 290
        height: 121
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"
        clip: true

        // Header bar (y: 1..28 inside tableBox)
        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            // Vertical column dividers (x=121.5 -> 25, x=230 -> 133.5 inside x=1)
            Rectangle {
                x: 25
                y: 6
                width: 1
                height: 15
                color: root.dk ? "#424242" : "#e5e5e5"
            }

            Text {
                x: 31
                y: 7
                text: "Name"
                color: root.dk ? "#fafafa" : "#060606"
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.QtRendering
            }

            Rectangle {
                x: 133.5
                y: 6
                width: 1
                height: 15
                color: root.dk ? "#424242" : "#e5e5e5"
            }

            Text {
                x: 139.5
                y: 7
                text: "Path"
                color: root.dk ? "#fafafa" : "#060606"
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.QtRendering
            }
        }

        // Header bottom rule
        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.dk ? "#383838" : "#e5e5e5"
        }
        Rectangle {
            x: 1; y: 29; width: parent.width - 2; height: 0.5
            color: root.dk ? "#2e2e2e" : "#e5e5e5"
        }

        // Zebra body rows
        Item {
            x: 1; y: 29.5; width: parent.width - 2; height: parent.height - 30.5
            clip: true

            Repeater {
                model: 6
                Rectangle {
                    x: 0
                    y: index === 0 ? 0 : (17.5 + (index - 1) * 18)
                    width: parent.width
                    height: index === 0 ? 17.5 : 18
                    color: (index % 2 === 1)
                           ? (root.dk ? "#292929" : "#f4f5f5")
                           : (root.dk ? "#1e1e1e" : "#ffffff")
                }
            }
        }
    }

    component SmallBtn: Rectangle {
        id: sBtn
        property string label: ""
        signal clicked()

        y: 161
        height: 20
        radius: 5
        color: sArea.pressed
               ? (root.dk ? "#3c3c3c" : "#d6d6d6")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: sBtn.label
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            id: sArea
            anchors.fill: parent
            onClicked: sBtn.clicked()
        }
    }

    SmallBtn {
        x: 95.5
        width: 62
        label: "Add..."
        onClicked: root.addRequested()
    }

    SmallBtn {
        x: 165.5
        width: 62
        label: "Remove"
        onClicked: root.removeRequested(root.selectedIndex)
    }

    SmallBtn {
        x: 236.5
        width: 149
        label: "Add current applications"
        onClicked: root.addCurrentRequested()
    }
}
