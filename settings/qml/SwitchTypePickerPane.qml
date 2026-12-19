// macOS 26 Accessibility Switch Type Picker pane — pixel-matched to
// AccessibilitySettingsExtension UAPAlternateMouseButtonsViewController-view-327x114 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 327
    implicitHeight: 114
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property int switchType: 0 // 0 = Physical switch, 1 = Facial expression

    signal switchTypeSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20
        text: "Choose a type of switch to perform the action"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Repeater {
        model: [
            { idx: 0, label: "Physical switch", y: 56 },
            { idx: 1, label: "Facial expression", y: 78 }
        ]
        delegate: Item {
            required property var modelData
            x: 20
            y: modelData.y
            width: 220
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.switchType === modelData.idx
                    ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                    : (root.dk ? "#343434" : "#dedede")

                Rectangle {
                    visible: root.switchType === modelData.idx
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.dk ? "#e1e1e1" : "#202020"
                }
            }

            Text {
                x: 22
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dk ? "#dfdfdf" : "#232323"
                renderType: Text.QtRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.switchType = modelData.idx
                    root.switchTypeSelected(modelData.idx)
                }
            }
        }
    }
}
