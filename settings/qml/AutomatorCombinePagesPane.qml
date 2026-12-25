import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 294
    implicitHeight: 58
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string label: "Combine documents by:"
    property int selectedIndex: 0 // 0 = Appending pages, 1 = Shuffling pages
    signal modeChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12
        y: 12.5
        text: root.label
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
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
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")

            Rectangle {
                visible: rItem.checked
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.dark ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: rItem.label
            color: root.dark ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: rItem.picked()
        }
    }

    RadioItem {
        y: 10
        label: "Appending pages"
        checked: root.selectedIndex === 0
        onPicked: { root.selectedIndex = 0; root.modeChanged(0) }
    }

    RadioItem {
        y: 25
        label: "Shuffling pages"
        checked: root.selectedIndex === 1
        onPicked: { root.selectedIndex = 1; root.modeChanged(1) }
    }
}
