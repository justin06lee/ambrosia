import QtQuick
import Ambrosia

// macOS 27.3 Accessibility — Head Pointer Camera Options > Facial Expressions tab (500×118)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var expressionRows: []
    property int selectedIndex: -1

    signal rowSelected(int index)

    implicitWidth: 500
    implicitHeight: 118
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 20
        y: 20.5
        text: qsTr("Configure an amount of expressiveness needed to perform each action:")
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 44
        width: 460
        height: 54
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e9e9e9"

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
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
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
