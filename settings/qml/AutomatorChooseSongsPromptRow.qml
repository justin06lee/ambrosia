import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 560
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string promptValue: ""
    property string placeholder: "Choose Songs"
    property bool allowMultiple: false
    signal promptEdited(string value)
    signal allowMultipleToggled(bool value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 14
        text: "Prompt:"
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 59
        y: 9
        width: 342
        height: 24
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Text {
            visible: promptInput.text.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: root.placeholder
            color: root.dark ? "#adadad" : "#8a8a8a"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        TextInput {
            id: promptInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.promptValue
            color: root.dark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: {
                root.promptValue = text
                root.promptEdited(text)
            }
        }
    }

    Item {
        x: 408
        y: 14
        width: 145
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.allowMultiple
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: "Allow multiple selection"
            color: root.dark ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.allowMultiple = !root.allowMultiple
                root.allowMultipleToggled(root.allowMultiple)
            }
        }
    }
}
