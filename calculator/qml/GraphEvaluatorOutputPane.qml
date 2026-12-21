import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Evaluator -> Output card
// (Evaluator.nib, 300x107).
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 107

    property bool dark: Theme.dark
    property string outputValue: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 29; y: 10; width: 65; height: 16
        text: "Output"
        color: root.textPrimary
        font.family: Theme.fontUi
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 24; width: 260; height: 63; radius: 12
        color: root.cardBg
    }

    Text {
        x: 118; y: 47.5; width: 12.5; height: 16
        text: "="
        color: root.textPrimary
        font.family: Theme.fontUi
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 132.5; y: 47.5; width: 135.5; height: 16
        text: root.outputValue
        color: root.textPrimary
        font.family: Theme.fontUi
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
