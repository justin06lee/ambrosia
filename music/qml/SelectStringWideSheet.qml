import QtQuick
import Ambrosia

// Music Select String Wide sheet (510x297 pt, measured offscreen from
// macOS 27.3 Music.app SelectStringWide.nib).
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

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"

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
            border.width: 0.5
            border.color: root.boxRim

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                color: "transparent"
                border.width: 0.5
                border.color: root.dark ? "#3a3a3a" : "#ededed"
            }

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
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 406; y: 248; width: 84; height: 24; radius: 6
            color: okMa.pressed ? root.accentPressed : root.accentBlue
            Text { anchors.centerIn: parent; text: "OK"; color: "#ffffff"; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.selectedIndex) }
        }
    }
}
