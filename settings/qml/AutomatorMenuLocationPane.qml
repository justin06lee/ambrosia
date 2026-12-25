// macOS 27.3 Golden Gate Automator New iDVD Menu pane — pixel-matched to
// New iDVD Menu main.nib (293x74) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 293
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property string menuName: ""
    property string placeholderText: "Menu name"
    property int locationIndex: 0 // 0 = At the main menu, 1 = At the current menu
    signal locationChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 4; width: 43; y: 14.5
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 54.5; y: 9; width: 229.5; height: 24; radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dk ? "#383636" : "#d9d9d9"
        Text {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            visible: root.menuName.length === 0
            text: root.placeholderText
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
        }
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter; text: root.menuName
            color: root.dk ? "#fafafa" : "#060606"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
            clip: true
            onTextEdited: root.menuName = text
        }
    }

    Text {
        x: 4; width: 43; y: 39
        horizontalAlignment: Text.AlignRight
        text: "Where:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    component RadioOpt: Item {
        id: ro
        property string label: ""
        property bool checked: false
        signal picked()
        x: 53.5; width: 170; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: ro.checked ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#393838" : "#e6e6e6")
            Rectangle { visible: ro.checked; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.dk ? "#e3e2e2" : "#212121" }
        }
        Text { x: 18; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: ro.label; color: root.dk ? "#dedddd" : "#272727"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering }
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
