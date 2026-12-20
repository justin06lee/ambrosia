// macOS 27.3 Golden Gate StandardAdditions Choose From List dialog — pixel-matched to
// ChooseFromList-win-340x128 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 340
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string prompt: "Please make your selection:"
    property var items: []
    property int selectedIndex: -1

    signal cancelled()
    signal accepted(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 20.5
        y: 20
        text: root.prompt
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 42
        width: 300
        height: 22
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3e3e3e" : "#eaeaea"
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.items
            delegate: Rectangle {
                required property int index
                required property string modelData
                width: ListView.view.width
                height: 20
                color: root.selectedIndex === index ? Theme.accent : "transparent"
                Text {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                    renderType: Text.QtRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                    onDoubleClicked: root.accepted(index)
                }
            }
        }
    }

    Rectangle {
        x: 176
        y: 84
        width: 66
        height: 24
        radius: 6
        color: canMa.pressed ? (root.dk ? "#464545" : "#e2e2e2") : (root.dk ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }
        MouseArea { id: canMa; anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 254
        y: 84
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? (root.dk ? "#464545" : "#e2e2e2") : (root.dk ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }
        MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.selectedIndex) }
    }
}
