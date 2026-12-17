import QtQuick
import Ambrosia

// Music Select String Wide sheet (510x297 pt, measured offscreen from
// macOS 26 Music.app SelectStringWide.nib).
Item {
    id: root

    property bool dark: false
    property string promptLabel: "Multiline Label"
    property var items: []
    property int selectedIndex: -1

    signal accepted(int selectedIndex)
    signal cancelled()

    implicitWidth: 510
    implicitHeight: 297

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxRim: dark ? "#353535" : "#e5e5e5"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 19; y: 10
            width: 472
            wrapMode: Text.WordWrap
            text: root.promptLabel
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Scrollable list box (20, 34, 470x189)
        Rectangle {
            x: 20; y: 34
            width: 470; height: 189
            color: root.boxBg
            border.width: 1
            border.color: root.boxRim

            ListView {
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                model: root.items
                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    width: ListView.view.width
                    height: 22
                    color: index === root.selectedIndex ? (root.dark ? "#2c4a75" : "#0066ff") : "transparent"
                    Text {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        color: index === root.selectedIndex ? "#ffffff" : root.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        renderType: Text.NativeRendering
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }

        Rectangle {
            x: 314; y: 248; width: 84; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 406; y: 248; width: 84; height: 24; radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.selectedIndex) }
        }
    }
}
