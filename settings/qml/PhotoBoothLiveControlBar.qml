// macOS 27.3 Golden Gate Photo Booth Live Video control bar — pixel-matched to
// Photo Booth MainMenu-LiveVideo_t0i0-720x60 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 720
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int captureMode: 1 // 0 = 4-up, 1 = Still, 2 = Movie

    signal captureModeSelected(int mode)
    signal effectsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // Left 3-segment capture mode control
    Rectangle {
        x: 19
        y: 18
        width: 92
        height: 24
        radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Rectangle {
            x: root.captureMode === 0 ? 0 : (root.captureMode === 1 ? 32 : 62)
            y: 0
            width: root.captureMode === 0 ? 32 : 30
            height: 24
            radius: 6
            color: root.dark ? "#565656" : "#d6d6d6"
        }

        Repeater {
            model: [
                { idx: 0, x: 0, w: 32 },
                { idx: 1, x: 32, w: 30 },
                { idx: 2, x: 62, w: 30 }
            ]
            delegate: MouseArea {
                required property var modelData
                x: modelData.x
                y: 0
                width: modelData.w
                height: 24
                onClicked: {
                    root.captureMode = modelData.idx
                    root.captureModeSelected(modelData.idx)
                }
            }
        }
    }

    // Right Effects button
    Rectangle {
        x: 605
        y: 18
        width: 96
        height: 24
        radius: 6
        color: effMa.pressed ? (root.dark ? "#444242" : "#dadada") : (root.dark ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Effects"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: effMa
            anchors.fill: parent
            onClicked: root.effectsRequested()
        }
    }
}
