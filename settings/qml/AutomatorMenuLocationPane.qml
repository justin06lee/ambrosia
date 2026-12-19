import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 293
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string menuName: ""
    property int locationIndex: 0 // 0 = At the main menu, 1 = At the current menu
    signal locationChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 4; width: 41.5; y: 14
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 54.5; y: 9; width: 229; height: 24; radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dk ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter; text: root.menuName
            color: root.dk ? "#e1e1e1" : "#212121"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
            clip: true
            onTextEdited: root.menuName = text
        }
    }

    Text {
        x: 4; width: 41.5; y: 40
        horizontalAlignment: Text.AlignRight
        text: "Where:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    component RadioOpt: Item {
        id: ro
        property string label: ""
        property bool checked: false
        signal picked()
        x: 53.5; width: 170; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: ro.checked ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#343434" : "#dedede")
            Rectangle { visible: ro.checked; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.dk ? "#e1e1e1" : "#202020" }
        }
        Text { x: 18; anchors.verticalCenter: parent.verticalCenter; text: ro.label; color: root.dk ? "#dddddd" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; onClicked: ro.picked() }
    }

    RadioOpt {
        y: 40; label: "At the main menu"; checked: root.locationIndex === 0
        onPicked: { root.locationIndex = 0; root.locationChanged(0) }
    }

    RadioOpt {
        y: 56; label: "At the current menu"; checked: root.locationIndex === 1
        onPicked: { root.locationIndex = 1; root.locationChanged(1) }
    }
}
