import QtQuick
import Ambrosia

// Feedback Assistant Issue Topic Picker pane (FBABugFormPickerViewController-view-887x540, 887x540pt).
// Measured against macOS 27.3 Feedback Assistant FBABugFormPickerViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 887
    implicitHeight: 540
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var topics: []
    property int selectedIndex: -1

    signal topicPicked(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e9e9e9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 91
        y: 12
        height: 24
        verticalAlignment: Text.AlignVCenter
        text: "What are you seeing an issue with?"
        font.family: Theme.uiFont
        font.pixelSize: 20
        font.weight: Font.Bold
        color: root.primaryText
    }

    Rectangle {
        x: 91
        y: 47
        width: 705
        height: 463
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.topics
            delegate: Rectangle {
                width: ListView.view.width
                height: 36
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: { root.selectedIndex = index; root.topicPicked(index) }
                }
            }
        }
    }
}
