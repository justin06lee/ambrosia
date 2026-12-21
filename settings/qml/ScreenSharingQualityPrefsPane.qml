import QtQuick
import Ambrosia

// Screen Sharing Quality preferences pane, pixel-matched to macOS 27.3
// Screen Sharing.app's QualityPreferencesModule.nib (395×90 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property int qualityMode: 0 // 0 = adapt quality (faster), 1 = full quality (more detailed)
    signal qualityModeChangedByUser(int mode)

    implicitWidth: 395
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#242424"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#424141" : "#dbdbdb")
    readonly property color radioDot: activeControls
        ? "#ffffff"
        : (dark ? "#e2e2e2" : "#212121")

    // Heading (x=15, y=11, w=364, h=22)
    Text {
        x: 15
        y: 11
        width: 364
        height: 22
        text: "When displaying a remote screen with a standard connection:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignTop
        clip: true
        renderType: Text.NativeRendering
    }

    // Two-row radio matrix (x=28, y=41 / y=59, 16×16 circles)
    Repeater {
        model: [
            "Adapt quality to network conditions (faster)",
            "Show the screen at full quality (more detailed)"
        ]
        Item {
            x: 28
            y: 41 + index * 18
            width: 330
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.qualityMode === index ? root.radioOnFill : root.radioOffFill

                Rectangle {
                    visible: root.qualityMode === index
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: modelData
                color: root.ctrlInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.qualityMode = index;
                    root.qualityModeChangedByUser(index);
                }
            }
        }
    }
}
