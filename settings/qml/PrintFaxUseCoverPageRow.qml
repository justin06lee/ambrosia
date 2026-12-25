import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool useCoverPage: false
    signal useCoverPageToggled(bool enabled)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color swOff: dark ? "#343434" : "#dedede"
    readonly property color swOn: dark ? "#3e3e3e" : "#d4d4d4"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 12; y: 6.5
        text: "Use Cover Page"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // macOS 27.3 Regular NSSwitch (116.5, 5, 44x20, r=10; knob 26x16 r=8)
    Rectangle {
        x: 116.5; y: 5; width: 44; height: 20; radius: 10
        color: root.useCoverPage ? root.swOn : root.swOff
        Rectangle {
            x: root.useCoverPage ? 16 : 2
            y: 2; width: 26; height: 16; radius: 8
            color: "#ffffff"
            Behavior on x { NumberAnimation { duration: Theme.reduceMotion ? 0 : 120; easing.type: Easing.OutCubic } }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.useCoverPage = !root.useCoverPage; root.useCoverPageToggled(root.useCoverPage) }
        }
    }
}
