// macOS 27.3 Accessibility Switch Type Picker pane — pixel-matched to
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

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int switchType: 0 // 0 = Physical switch, 1 = Facial expression

    signal switchTypeSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 20
        text: "Choose a type of switch to perform the action"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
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
                    ? (root.dark ? "#434141" : "#dbdbdb")
                    : (root.dark ? "#393838" : "#e6e6e6")

                Rectangle {
                    visible: root.switchType === modelData.idx
                    anchors.centerIn: parent
                    width: 4.5
                    height: 4.5
                    radius: 2.25
                    color: root.dark ? "#e3e2e2" : "#212121"
                }
            }

            Text {
                x: 22
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#dedddd" : "#272727"
                renderType: Text.NativeRendering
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
