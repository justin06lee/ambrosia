import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 294
    implicitHeight: 58
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string label: "Combine documents by:"
    property int selectedIndex: 0 // 0 = Appending pages, 1 = Shuffling pages
    signal modeChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12
        y: 21.5
        text: root.label
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    component RadioItem: Item {
        id: rItem
        property string label: ""
        property bool checked: false
        signal picked()

        x: 147.5
        width: 140
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 7
            color: rItem.checked
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")

            Rectangle {
                visible: rItem.checked
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.dk ? "#e1e1e1" : "#202020"
            }
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: rItem.label
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: rItem.picked()
        }
    }

    RadioItem {
        y: 19
        label: "Appending pages"
        checked: root.selectedIndex === 0
        onPicked: { root.selectedIndex = 0; root.modeChanged(0) }
    }

    RadioItem {
        y: 34
        label: "Shuffling pages"
        checked: root.selectedIndex === 1
        onPicked: { root.selectedIndex = 1; root.modeChanged(1) }
    }
}
