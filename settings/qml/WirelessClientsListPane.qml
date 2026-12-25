import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 520
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property var clients: []
    property int selectedIndex: -1
    signal clientSelected(int index)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#fafafa" : "#060606"
    readonly property color boxBg: dk ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dk ? "#3a3a3a" : "#e8e8e8"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 9
        width: 180
        horizontalAlignment: Text.AlignRight
        text: "Wireless Clients:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 207
        y: 8
        width: 293
        height: 173
        color: root.boxBg
        border.width: 1
        border.color: root.boxBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.clients
            delegate: Rectangle {
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.selectedIndex ? "#ffffff" : root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.clientSelected(index)
                    }
                }
            }
        }
    }
}
