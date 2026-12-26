import QtQuick
import Ambrosia

// Mail File ▸ Import Mailboxes assistant step pane, pixel-matched to
// macOS 27.3 Mail's ImportAssistant.nib (323×219 pt).
Rectangle {
    id: root

    implicitWidth: 323
    implicitHeight: 219
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string heading: "Import data from:"
    property var sources: []
    property int selectedSource: 0
    property string statusText: ""
    property string detailText: ""

    signal sourceSelected(int index)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 19; y: 15.5; width: root.width - 38; height: 16
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Column {
        x: 30; y: 37; width: 243; spacing: 8
        Repeater {
            model: root.sources
            delegate: Row {
                required property string modelData
                required property int index
                spacing: 6
                Rectangle {
                    width: 16; height: 16; radius: 8
                    color: root.selectedSource === index
                        ? "#017aff"
                        : (root.dark ? "#403f3f" : "#ebebeb")
                    Rectangle {
                        anchors.centerIn: parent; width: 6; height: 6; radius: 3
                        visible: root.selectedSource === index; color: "#ffffff"
                    }
                }
                Text {
                    text: modelData; color: root.labelInk
                    font.family: Theme.uiFont; font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: { root.selectedSource = index; root.sourceSelected(index); } }
            }
        }
    }

    Text {
        x: 29; y: 57; width: 265; height: 16
        visible: root.detailText.length > 0
        text: root.detailText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 50; y: 83; width: 244; height: 14
        visible: root.statusText.length > 0
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
}
