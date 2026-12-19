import QtQuick
import Ambrosia

// macOS 26 Accessibility — Head Pointer Camera Options > Facial Expressions tab (500×118)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property var expressionRows: []
    property int selectedIndex: -1

    signal rowSelected(int index)

    implicitWidth: 500
    implicitHeight: 118
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    Text {
        x: 20
        y: 20.5
        text: qsTr("Configure an amount of expressiveness needed to perform each action:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 44
        width: 460
        height: 54
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3e3e3e" : "#eaeaea"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.expressionRows
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex
                    ? (root.dk ? "#0a58ca" : "#0064e1")
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.label || "")
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.rowSelected(index)
                    }
                }
            }
        }
    }
}
